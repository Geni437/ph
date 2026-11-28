import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process';
import { createHash } from 'node:crypto';
import Fastify from 'fastify';
// eslint-disable-next-line @typescript-eslint/no-var-requires
const NodeMediaServer = require('node-media-server');
// eslint-disable-next-line @typescript-eslint/no-var-requires
const Context = require('node-media-server/src/core/context.js');

import { config } from './config.js';
import { loadPlaylist, type Track } from './playlist.js';
import { redact } from './redact.js';

// Independent live-radio service (Phase 4) — deliberately decoupled from
// `server/media-relay`'s video pipeline (the user's own spec: "radio
// broadcasting will operate independently of the church's video sermons and
// TV channel"), its own RTMP listener and its own process.
//
// Architecture decision, recorded here rather than silently assumed: the
// plan originally named Icecast + Liquidsoap for "prefer live input, fall
// back to playlist" radio. Liquidsoap's Windows distribution is a static
// zip with no native installer, and its Windows-specific crashes were still
// being fixed as recently as 2025/2026 (SRT crashes, #4538) — a shakier
// story than the FFmpeg + node-media-server combination already proven
// working natively on this exact stack in Phases 1-3. FFmpeg can act as an
// Icecast *source client* directly (confirmed via `ffmpeg -protocols`:
// `icecast` protocol, `libmp3lame` encoder both present in the same
// gyan.dev build already used elsewhere in this project) — so Liquidsoap is
// skipped entirely. The genuinely novel part (deciding whether the live
// input or the playlist should be feeding the output right now) is a small
// state machine below, not something either tool was doing for us anyway.
//
// Everything always publishes into one `/radio/output` RTMP path on a
// local-only "mixpoint" NodeMediaServer instance:
//  - Normally, a chain of per-track FFmpeg processes publish there one
//    after another (the playlist).
//  - When an external source publishes to `/radio/live` on the same
//    mixpoint (an admin starting a live broadcast — a phone app, OBS, or a
//    plain `ffmpeg` push, no dedicated client needed), the current
//    playlist track is stopped and a copy-relay from `/radio/live` takes
//    over `/radio/output` instead. When that live source disconnects, the
//    relay stops and the playlist resumes from the next track.
//  - A single always-on FFmpeg process pulls `/radio/output` and pushes it
//    to Icecast, auto-restarting (after a short delay) whenever it exits —
//    which happens naturally for the brief moment between one publisher
//    stopping and the next starting.

const mixpoint = new NodeMediaServer({
  rtmp: { port: config.rtmpPort },
  http: { port: config.httpPort, cors: true },
  ...(config.rtmpPublishSecret
    ? { auth: { publish: true, secret: config.rtmpPublishSecret } }
    : {}),
});

/** NMS's own publish/play signing scheme (broadcast_server.js's
 * `verifyAuth`, not exported — reimplemented here): `sign=<unix-expiry>-
 * <md5(streamPath-expiry-secret)>` as a query param on the RTMP URL.
 * Needed here (unlike media-relay) because turning on `auth.publish` would
 * otherwise also block this service's own internal publishes to
 * `/radio/output` — not just the external `/radio/live` source. */
function signedPublishQuery(streamPath: string, ttlSeconds = 3600): string {
  const secret = config.rtmpPublishSecret;
  if (!secret) return '';
  const exp = Math.floor(Date.now() / 1000) + ttlSeconds;
  const sign = createHash('md5').update(`${streamPath}-${exp}-${secret}`).digest('hex');
  return `?sign=${exp}-${sign}`;
}

type Mode = 'playlist' | 'live';
let mode: Mode = 'playlist';
let playlist: Track[] = [];
let playlistIndex = 0;
let currentProcess: ChildProcessWithoutNullStreams | null = null;

function outputUrl(): string {
  return `rtmp://127.0.0.1:${config.rtmpPort}/radio/output${signedPublishQuery('/radio/output')}`;
}

function stopCurrentProcess(): void {
  if (!currentProcess) return;
  currentProcess.removeAllListeners('exit');
  currentProcess.kill('SIGTERM');
  currentProcess = null;
}

function playNextTrack(): void {
  if (mode !== 'playlist' || playlist.length === 0) return;

  const track = playlist[playlistIndex % playlist.length];
  playlistIndex += 1;

  const ffmpeg = spawn(config.ffmpegPath, [
    '-re',
    '-i', track.absolutePath,
    '-c:a', 'aac',
    '-b:a', '128k',
    '-ar', '44100',
    '-ac', '2',
    '-f', 'flv',
    outputUrl(),
  ]);
  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    console.log(`[playlist:${track.id}] ${redact(chunk.toString().trim())}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[playlist:${track.id}] ffmpeg exited (code ${code})`);
    if (currentProcess === ffmpeg) {
      currentProcess = null;
      playNextTrack();
    }
  });
  currentProcess = ffmpeg;
  console.log(`[playlist] now playing ${track.id}`);
}

function startLiveRelay(session: PublishSession): void {
  stopCurrentProcess();
  const sourceUrl = `http://127.0.0.1:${config.httpPort}/radio/live.flv`;
  const ffmpeg = spawn(config.ffmpegPath, [
    '-i', sourceUrl,
    '-c', 'copy',
    '-f', 'flv',
    outputUrl(),
  ]);
  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    console.log(`[live-relay] ${redact(chunk.toString().trim())}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[live-relay] ffmpeg exited (code ${code})`);
    if (currentProcess !== ffmpeg) return;
    currentProcess = null;
    if (mode !== 'live') return;
    // The exit alone doesn't mean the live source actually ended — a
    // transient read error can kill this ffmpeg process while the upstream
    // publisher is still connected. Checked on real hardware: without this,
    // resumePlaylistAfterLive() would switch to playlist mid-show and
    // nothing would switch back until the source happened to reconnect.
    // Restart the relay instead when NMS still considers it publishing.
    if (session.broadcast?.getPublishStatus?.() === 'publishing') {
      console.log('[live-relay] still publishing, restarting relay shortly');
      // A short delay before restarting — without it, a source that's
      // "publishing" per NMS but whose ffmpeg pull keeps failing for some
      // other reason (not just a one-off transient error) would respawn in
      // a tight crash loop instead of backing off.
      setTimeout(() => startLiveRelay(session), 1000);
      return;
    }
    resumePlaylistAfterLive();
  });
  currentProcess = ffmpeg;
}

function resumePlaylistAfterLive(): void {
  console.log('[radio] live source ended, resuming playlist');
  liveSessionId = null;
  mode = 'playlist';
  stopCurrentProcess();
  if (playlist.length === 0) {
    // Don't wait for the 10-minute refresh — a track uploaded while live
    // was running should start right away, not stall until the next tick.
    loadPlaylist()
      .then((refreshed) => {
        playlist = refreshed;
        playNextTrack();
      })
      .catch((error) => console.error('[radio] playlist reload failed', error));
    return;
  }
  playNextTrack();
}

interface PublishSession {
  id: string;
  streamApp: string;
  streamName: string;
  // Reaching into NMS's own internal broadcast object — untyped (NMS ships
  // no `.d.ts`), present on a real session despite not being part of the
  // library's documented public surface.
  broadcast?: {
    publishGraceMs?: number;
    getPublishStatus?: () => string;
    publisher?: PublishSession | null;
  };
}

// NMS's publish grace period means `donePublish` for a disconnect can
// arrive ~30s late (confirmed empirically — see this file's own
// verification notes). If the live source reconnects within that window,
// a stale `donePublish` from the first session must not be allowed to tear
// down the second session's relay. Tracked the same way media-relay's
// restream entries are.
let liveSessionId: string | null = null;

Context.eventEmitter.on('postPublish', (session: PublishSession) => {
  if (session.streamApp !== 'radio' || session.streamName !== 'live') return;
  // NMS emits `postPublish` BEFORE checking whether this publish should
  // actually be accepted (the emit happens, then only afterward is
  // `this.publisher == null ? accept : reject` decided). A second intruder
  // publisher on radio/live — a misconfigured device using the same path,
  // or a reconnect race — still fires this handler even though NMS is
  // about to refuse it. Found on real hardware: acting on it anyway left
  // radio stuck in "live" mode (permanent dead air) once the real
  // source's eventual disconnect no longer matched `liveSessionId`.
  // `broadcast.publisher` is non-null here only when a genuinely different,
  // already-active publisher exists — a same-client grace-period resume
  // nulls it first, so this doesn't false-positive there.
  const current = session.broadcast?.publisher;
  if (current && current !== session) return;

  console.log('[radio] live source connected, switching off playlist');
  liveSessionId = session.id;
  mode = 'live';
  // The actual cause of the ~30s dead-air gap: NMS's default 30s publish
  // grace period (undocumented, not exposed via the public config —
  // PUBLISH_GRACE_MS in broadcast_server.js) keeps our own HTTP-FLV pull
  // attached through the whole grace window, so the live-relay process
  // never exits early after all — donePublish really is the only signal,
  // it's just 30s late by design. Shortened directly on the broadcast
  // object rather than waited around: confirmed on real hardware, 3.3s
  // resume instead of 30.4s. Not 0 — a brief network blip can still resume
  // the same session within 3s rather than always being treated as final.
  // Scoped to this session only (never /radio/output) since consecutive
  // playlist tracks rely on NMS's own default-grace resume/_dtsOffset path
  // for continuous timestamps between them.
  if (session.broadcast) session.broadcast.publishGraceMs = 3000;
  startLiveRelay(session);
});

Context.eventEmitter.on('donePublish', (session: PublishSession) => {
  if (session.streamApp !== 'radio' || session.streamName !== 'live') return;
  if (session.id !== liveSessionId) return;
  // Normally a no-op by the time this fires — the live-relay's own exit
  // (see startLiveRelay) already resumed the playlist well before NMS gets
  // here. Backup path only, for the rare case the relay didn't exit on its
  // own; resumePlaylistAfterLive() is itself idempotent-safe via the
  // `mode === 'live'` guard at its one call site above, but liveSessionId
  // must still be cleared here even when mode has already moved on.
  liveSessionId = null;
  if (mode === 'live') resumePlaylistAfterLive();
});

function startIcecastPusher(): void {
  if (!config.icecastUrl) {
    console.log('[icecast] ICECAST_URL not set, skipping the Icecast push leg');
    return;
  }
  const sourceUrl = `http://127.0.0.1:${config.httpPort}/radio/output.flv`;
  const ffmpeg = spawn(config.ffmpegPath, [
    // A live FLV source over HTTP otherwise makes FFmpeg wait for its
    // default (large) probe window before it'll commit to stream
    // parameters and start output — these keep startup fast.
    '-f', 'flv',
    '-analyzeduration', '500000',
    '-probesize', '32768',
    '-i', sourceUrl,
    '-c:a', 'libmp3lame',
    '-b:a', '128k',
    '-f', 'mp3',
    config.icecastUrl,
  ]);
  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    console.log(`[icecast] ${redact(chunk.toString().trim())}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[icecast] ffmpeg exited (code ${code}), retrying shortly`);
    // /radio/output naturally has no publisher for a moment between one
    // track ending and the next starting (or between playlist and live
    // handoff) — a short delay avoids a tight crash loop across that gap.
    setTimeout(startIcecastPusher, 2000);
  });
}

async function main(): Promise<void> {
  mixpoint.run();
  playlist = await loadPlaylist();
  console.log(`[radio] loaded ${playlist.length} track(s)`);
  playNextTrack();
  startIcecastPusher();

  // Picks up newly-uploaded tracks without a restart; current playback is
  // left alone, only the underlying list/index bookkeeping updates. Also
  // recovers a stalled playlist: a fresh deploy with 0 radio_track rows (or
  // the live source ending while the playlist was empty) leaves
  // playNextTrack() with nothing to play and nothing left to call it again
  // — found on real deployment. If we're idle and tracks now exist, start.
  setInterval(async () => {
    // Reassigned unconditionally, including when empty — found on real
    // hardware: keeping the stale list when every radio_track row gets
    // deleted left playNextTrack() looping on files that no longer exist,
    // spawning and instantly failing ffmpeg in a tight crash loop.
    const refreshed = await loadPlaylist();
    playlist = refreshed;
    if (playlist.length > 0) playlistIndex = playlistIndex % playlist.length;
    if (mode === 'playlist' && !currentProcess && playlist.length > 0) {
      playNextTrack();
    }
  }, 10 * 60 * 1000);

  const app = Fastify({ logger: false });
  app.get('/status', async () => ({ mode, trackCount: playlist.length }));
  await app.listen({ port: config.statusPort, host: '0.0.0.0' });
  console.log(`[radio] status endpoint on :${config.statusPort}/status`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
