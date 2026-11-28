import { spawn, type ChildProcessWithoutNullStreams } from 'node:child_process';
import { mkdirSync, rmSync } from 'node:fs';
import { join } from 'node:path';
// node-media-server ships no type definitions (plain JS, no `.d.ts`) — required
// via a thin typed wrapper below rather than sprinkled `any` at every call site.
// eslint-disable-next-line @typescript-eslint/no-var-requires
const NodeMediaServer = require('node-media-server');
// eslint-disable-next-line @typescript-eslint/no-var-requires
const Context = require('node-media-server/src/core/context.js');

interface PublishSession {
  streamApp: string;
  streamName: string;
}

const RTMP_PORT = Number(process.env.RTMP_PORT ?? 1935);
const HTTP_PORT = Number(process.env.HTTP_PORT ?? 8000);
const HLS_DIR = process.env.HLS_DIR ?? join(process.cwd(), 'data', 'hls');
const FFMPEG_PATH = process.env.FFMPEG_PATH ?? 'ffmpeg';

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
});

const hlsProcesses = new Map<string, ChildProcessWithoutNullStreams>();

function startHlsTransmux(session: PublishSession): void {
  const key = `${session.streamApp}/${session.streamName}`;
  if (hlsProcesses.has(key)) return;

  const outputDir = join(HLS_DIR, session.streamApp, session.streamName);
  mkdirSync(outputDir, { recursive: true });

  const sourceUrl = `http://127.0.0.1:${HTTP_PORT}/${session.streamApp}/${session.streamName}.flv`;
  const ffmpeg = spawn(FFMPEG_PATH, [
    '-i', sourceUrl,
    '-c', 'copy',
    '-f', 'hls',
    '-hls_time', '2',
    '-hls_list_size', '6',
    '-hls_flags', 'delete_segments',
    join(outputDir, 'index.m3u8'),
  ]);

  ffmpeg.stderr.on('data', (chunk: Buffer) => {
    // FFmpeg logs its own progress/errors to stderr even on success — only
    // surface it, never treat its presence alone as a failure.
    console.log(`[hls:${key}] ${chunk.toString().trim()}`);
  });
  ffmpeg.on('exit', (code) => {
    console.log(`[hls:${key}] ffmpeg exited (code ${code})`);
    hlsProcesses.delete(key);
  });

  hlsProcesses.set(key, ffmpeg);
  console.log(`[hls:${key}] started, serving /hls/${session.streamApp}/${session.streamName}/index.m3u8`);
}

function stopHlsTransmux(session: PublishSession): void {
  const key = `${session.streamApp}/${session.streamName}`;
  const ffmpeg = hlsProcesses.get(key);
  if (!ffmpeg) return;
  ffmpeg.kill('SIGTERM');
  hlsProcesses.delete(key);

  // Segments are only useful while the stream is live — clear them so a new
  // broadcast doesn't start by briefly serving stale video.
  rmSync(join(HLS_DIR, session.streamApp, session.streamName), { recursive: true, force: true });
}

Context.eventEmitter.on('postPublish', (session: PublishSession) => {
  startHlsTransmux(session);
});
Context.eventEmitter.on('donePublish', (session: PublishSession) => {
  stopHlsTransmux(session);
});

nms.run();
