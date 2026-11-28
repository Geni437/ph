import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process';
import { mkdirSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { redact } from './redact.js';
// node-media-server ships no type definitions (plain JS, no `.d.ts`) — required
// via a thin typed wrapper below rather than sprinkled `any` at every call site.
// eslint-disable-next-line @typescript-eslint/no-var-requires
const NodeMediaServer = require('node-media-server');
// eslint-disable-next-line @typescript-eslint/no-var-requires
const Context = require('node-media-server/src/core/context.js');

interface PublishSession {
  id: string;
  streamApp: string;
  streamName: string;
  // Reaching into NMS's own internal broadcast object — untyped (NMS ships
  // no `.d.ts`), present on a real session despite not being part of the
  // library's documented public surface.
  broadcast?: {
    publishGraceMs?: number;
    publisher?: PublishSession | null;
  };
}

const RTMP_PORT = Number(process.env.RTMP_PORT ?? 1935);
const HTTP_PORT = Number(process.env.HTTP_PORT ?? 8000);
const HLS_DIR = process.env.HLS_DIR ?? join(process.cwd(), 'data', 'hls');
const FFMPEG_PATH = process.env.FFMPEG_PATH ?? 'ffmpeg';

// Full rtmp:// ingest URLs, stream key included (Facebook/YouTube each embed
// it in the URL path, not as a separate parameter) — Phase 3, multi-
// destination restream. Either or both may be unset; a stream still goes to
// the Members App (HLS) with no restream configured at all. One stream key
// pair for now (env vars, matching how the rest of this service is
// configured) rather than a per-broadcast admin UI — that's the natural next
// step once this mechanism itself is proven, not before.
const FACEBOOK_RTMP_URL = process.env.FACEBOOK_RTMP_URL;
const YOUTUBE_RTMP_URL = process.env.YOUTUBE_RTMP_URL;

// Found on real hardware: with no publish auth, anyone who can reach this
// port can broadcast to the church's live stream — there was never any
// check at all. Optional (unset = no auth, same as before) so local/dev
// testing needs no setup, but should be set before this port is reachable
// from anything beyond localhost. The Broadcast Studio app will need to
// generate a matching signed URL (see `signedPublishQuery` below for the
// exact scheme — NMS's own, not invented here).
const RTMP_PUBLISH_SECRET = process.env.RTMP_PUBLISH_SECRET;

mkdirSync(HLS_DIR, { recursive: true });

// Free node-media-server v4 does RTMP ingest + relay + HTTP-FLV only — HLS
// output is a paid-tier-only feature there (see its README's "Commercial
// version" section). So HLS is produced ourselves: FFmpeg pulls the just-
// published stream back over HTTP-FLV (confirmed route: `/:app/:name.flv`)
// and transmuxes to HLS, written into a directory NMS itself serves
// statically — no second HTTP server needed.
const nms = new NodeMediaServer({
  rtmp: { port: RTMP_PORT },
  http: {
    port: HTTP_PORT,
    cors: true,
  },
  static: {
    router: '/hls',
    root: HLS_DIR,
  },
  ...(RTMP_PUBLISH_SECRET ? { auth: { publish: true, secret: RTMP_PUBLISH_SECRET } } : {}),
});

interface RestreamEntry {
  sessionId: string;
  ffmpeg: ChildProcessWithoutNullStreams;
}
// Keyed by `app/name`, but each entry also pins the session.id that started
// it. NMS's publish grace period means `donePublish` for a disconnect can
// arrive ~30s late — if a reconnect under the same app/name already started
// a new process by then, a key-only lookup would let that stale event kill
// the new, currently-live process. Checking sessionId before touching
// anything prevents that.
const restreamProcesses = new Map<string, RestreamEntry>();

// A single FFmpeg process, stream-copy only, fans the one incoming program
// out to every configured destination at once via the `tee` muxer — one
// decode-free pull from node-media-server's HTTP-FLV output, not one ffmpeg
// per destination. HLS is always one of the legs (the Members App always
// needs it); Facebook/YouTube legs are appended only when their env var is
// set, so this works unchanged in dev with no restream keys configured.
// Only the `live` app (the Broadcast Studio's services) goes to Facebook/YouTube.
// The 24/7 TV channel publishes under `tv` and must stay HLS-only, or it would
// restream to the church's social pages around the clock.
function restreamsToSocial(session: PublishSession): boolean {
  return session.streamApp === 'live';
}

function teeDestination(outputDir: string, social: boolean): string {
  // The tee muxer's own spec syntax uses backslash as an escape character,
  // which silently mangles a Windows absolute path (`C:\Users\...` loses
  // every backslash). FFmpeg accepts forward slashes in paths on Windows
  // too, so that's used here specifically to sidestep tee's parsing rather
  // than fighting it with manual escaping.
  const hlsPath = join(outputDir, 'index.m3u8').replace(/\\/g, '/');
  const legs = [
    `[f=hls:hls_time=2:hls_list_size=6:hls_flags=delete_segments]${hlsPath}`,
  ];
  if (social && FACEBOOK_RTMP_URL) legs.push(`[f=flv]${FACEBOOK_RTMP_URL}`);
  if (social && YOUTUBE_RTMP_URL) legs.push(`[f=flv]${YOUTUBE_RTMP_URL}`);
  return legs.join('|');
}

function startRestream(session: PublishSession): void {
  const key = `${session.streamApp}/${session.streamName}`;
  const existing = restreamProcesses.get(key);
  if (existing) {
    // Same session already has a process (e.g. NMS's grace-period "resume"
    // re-firing postPublish) — leave it running.
    if (existing.sessionId === session.id) return;
    // A different session under the same key: the old one is stale (its
    // donePublish just hasn't arrived yet — see RestreamEntry's comment).
    // Replace it rather than silently keeping the dead one.
    existing.ffmpeg.kill('SIGTERM');
    restreamProcesses.delete(key);
  }

  const outputDir = join(HLS_DIR, session.streamApp, session.streamName);
  mkdirSync(outputDir, { recursive: true });

  const sourceUrl = `http://127.0.0.1:${HTTP_PORT}/${session.streamApp}/${session.streamName}.flv`;
  const ffmpeg = spawn(FFMPEG_PATH, [
    // NMS's FLV header always advertises an audio track, so without these,
    // FFmpeg waits for audio data until it's read the default 5MB probe
    // window before committing to stream mapping — on a video-only publish
    // (no audio ever arrives) that's several minutes of nothing. Found on
    // real hardware: a high-bitrate source happened to hit 5MB fast enough
    // to mask this locally.
    '-analyzeduration', '1000000',
    '-probesize', '32768',
    '-i', sourceUrl,
    '-c', 'copy',
    // The trailing `?` makes a missing stream non-fatal (FFmpeg's optional-
    // stream mapping syntax) — found on real hardware: without it, a
    // video-only or audio-only publish (e.g. a camera-only Studio mode, or
    // a test push with no audio) failed to start the restream at all.
    '-map', '0:v:0?',
    '-map', '0:a:0?',
    '-f', 'tee',
    teeDestination(outputDir, restreamsToSocial(session)),
  ]);

  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    // FFmpeg logs its own progress/errors to stderr even on success — only
    // surface it, never treat its presence alone as a failure.
    console.log(`[restream:${key}] ${redact(chunk.toString().trim())}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[restream:${key}] ffmpeg exited (code ${code})`);
    // Only clear the entry if it's still this process — a newer session may
    // already have replaced it (see RestreamEntry's comment).
    if (restreamProcesses.get(key)?.ffmpeg === ffmpeg) restreamProcesses.delete(key);
  });

  restreamProcesses.set(key, { sessionId: session.id, ffmpeg });
  const social = restreamsToSocial(session);
  const destinations = ['HLS', social && FACEBOOK_RTMP_URL && 'Facebook', social && YOUTUBE_RTMP_URL && 'YouTube']
    .filter(Boolean)
    .join(', ');
  console.log(`[restream:${key}] started -> ${destinations}`);
}

function stopRestream(session: PublishSession): void {
  const key = `${session.streamApp}/${session.streamName}`;
  const entry = restreamProcesses.get(key);
  if (!entry || entry.sessionId !== session.id) return;
  entry.ffmpeg.kill('SIGTERM');
  restreamProcesses.delete(key);

  // Segments are only useful while the stream is live — clear them so a new
  // broadcast doesn't start by briefly serving stale video.
  rmSync(join(HLS_DIR, session.streamApp, session.streamName), { recursive: true, force: true });
}

Context.eventEmitter.on('postPublish', (session: PublishSession) => {
  // NMS emits `postPublish` BEFORE checking whether this publish should
  // actually be accepted (see broadcast_server.js: the emit happens, then
  // only afterward `this.publisher == null ? accept : reject`). So a second
  // publisher on an already-live key still fires this handler, even though
  // NMS is about to refuse it. Found on real hardware: acting on it anyway
  // tore down the real session's ffmpeg and retagged state with the
  // about-to-be-rejected session's id, permanently orphaning the real
  // session's process once its own donePublish no longer matched anything.
  // `broadcast.publisher` is non-null here only when a genuinely different,
  // already-active publisher exists — a same-client grace-period resume
  // nulls it first (`_resumePublish`), so this doesn't false-positive there.
  const current = session.broadcast?.publisher;
  if (current && current !== session) return;

  // NMS's default 30s publish grace period (undocumented, not exposed via
  // the public config — PUBLISH_GRACE_MS in broadcast_server.js) means a
  // real broadcast ending leaves viewers on ~30s of stale/frozen HLS before
  // donePublish fires and this gets torn down. Shortened the same way as
  // radio's live source, and for the same reason — confirmed there as
  // 3.3s instead of 30.4s. Not 0, so a brief reconnect can still resume
  // the same session rather than always being treated as final.
  if (session.broadcast) session.broadcast.publishGraceMs = 3000;
  startRestream(session);
});
Context.eventEmitter.on('donePublish', (session: PublishSession) => {
  stopRestream(session);
});

nms.run();
