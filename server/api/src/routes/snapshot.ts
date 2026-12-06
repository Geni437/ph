import { spawn } from 'node:child_process';
import type { FastifyInstance } from 'fastify';
import { config } from '../config.js';

// A still of what the 24/7 TV channel is airing, for the admin's programme
// guide preview. One frame is grabbed from media-relay's local HTTP-FLV at most
// every few seconds and shared by every viewer, so the preview costs the
// server's slow uplink a few kB rather than a video stream.
const relayHttp = process.env.RELAY_HTTP_URL ?? 'http://127.0.0.1:8000';
const MAX_AGE_MS = 5000;

let cached: { jpeg: Buffer; at: number } | null = null;
let inFlight: Promise<Buffer | null> | null = null;

function grab(): Promise<Buffer | null> {
  return new Promise((resolve) => {
    const ffmpeg = spawn(config.ffmpegPath, [
      '-v', 'error', '-rw_timeout', '5000000', '-probesize', '512k', '-analyzeduration', '2000000',
      '-i', `${relayHttp}/tv/channel.flv`,
      '-frames:v', '1', '-vf', 'scale=480:-2', '-q:v', '6', '-c:v', 'mjpeg', '-f', 'image2pipe', 'pipe:1',
    ], { stdio: ['ignore', 'pipe', 'pipe'], windowsHide: true });
    const chunks: Buffer[] = [];
    let errors = '';
    ffmpeg.stdout.on('data', (chunk: Buffer) => chunks.push(chunk));
    ffmpeg.stderr.on('data', (chunk: Buffer) => { errors = (errors + chunk.toString()).slice(-500); });
    const timer = setTimeout(() => ffmpeg.kill(), 12000);
    ffmpeg.on('close', (code) => {
      clearTimeout(timer);
      const jpeg = Buffer.concat(chunks);
      if (jpeg.length === 0) console.warn(`[snapshot] no frame (exit ${code}) ${errors.trim()}`);
      resolve(jpeg.length > 0 ? jpeg : null);
    });
    ffmpeg.on('error', (error) => {
      console.warn(`[snapshot] ${error.message}`);
      resolve(null);
    });
  });
}

export async function snapshotRoutes(app: FastifyInstance) {
  app.get('/api/tv/snapshot.jpg', async (_request, reply) => {
    if (!cached || Date.now() - cached.at > MAX_AGE_MS) {
      inFlight ??= grab().finally(() => { inFlight = null; });
      const jpeg = await inFlight;
      if (jpeg) cached = { jpeg, at: Date.now() };
    }
    if (!cached) return reply.code(503).send({ error: 'The TV channel is not on air.' });
    return reply
      .header('content-type', 'image/jpeg')
      .header('cache-control', 'no-store')
      .send(cached.jpeg);
  });
}
