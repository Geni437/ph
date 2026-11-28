import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process';
import Fastify from 'fastify';
// eslint-disable-next-line @typescript-eslint/no-var-requires
const NodeMediaServer = require('node-media-server');
// eslint-disable-next-line @typescript-eslint/no-var-requires
const Context = require('node-media-server/src/core/context.js');

import { config } from './config.js';
import { loadPlaylist, type Track } from './playlist.js';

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
});

type Mode = 'playlist' | 'live';
let mode: Mode = 'playlist';
let playlist: Track[] = [];
let playlistIndex = 0;
let currentProcess: ChildProcessWithoutNullStreams | null = null;

function outputUrl(): string {
  return `rtmp://127.0.0.1:${config.rtmpPort}/radio/output`;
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
    console.log(`[playlist:${track.id}] ${chunk.toString().trim()}`);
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

function startLiveRelay(): void {
  stopCurrentProcess();
  const sourceUrl = `http://127.0.0.1:${config.httpPort}/radio/live.flv`;
  const ffmpeg = spawn(config.ffmpegPath, [
    '-i', sourceUrl,
    '-c', 'copy',
    '-f', 'flv',
    outputUrl(),
  ]);
  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    console.log(`[live-relay] ${chunk.toString().trim()}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[live-relay] ffmpeg exited (code ${code})`);
    if (currentProcess !== ffmpeg) return;
    currentProcess = null;
    // Found on real hardware: NMS's `donePublish` for the live source can
    // arrive ~30s after the actual disconnect (its own publish grace
    // period), leaving ~30s of dead air if that's what triggers resuming
    // the playlist. This relay process's own exit is a much earlier,
    // organic signal that the live source is really gone (its HTTP-FLV
    // pull fails once the underlying publish truly ends) — treat it as the
    // real "live ended" trigger; donePublish below becomes just a backup
    // for correctness of liveSessionId/mode bookkeeping.
    if (mode === 'live') resumePlaylistAfterLive();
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
  console.log('[radio] live source connected, switching off playlist');
  liveSessionId = session.id;
  mode = 'live';
  startLiveRelay();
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
    console.log(`[icecast] ${chunk.toString().trim()}`);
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
