import { spawn } from 'node:child_process';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import type { FastifyInstance } from 'fastify';
import { config, filesDir } from '../config.js';
import { getMediaItem } from '../db/media_items.js';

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

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** One frame from a stored video, a tenth of the way in (past any black lead-in). */
function grabFrom(path: string, atSeconds: number): Promise<Buffer | null> {
  return new Promise((resolve) => {
    const ffmpeg = spawn(config.ffmpegPath, [
      '-v', 'error', '-ss', atSeconds.toFixed(1), '-i', path,
      '-frames:v', '1', '-vf', 'scale=480:-2', '-q:v', '6', '-c:v', 'mjpeg', '-f', 'image2pipe', 'pipe:1',
    ], { stdio: ['ignore', 'pipe', 'ignore'], windowsHide: true });
    const chunks: Buffer[] = [];
    ffmpeg.stdout.on('data', (chunk: Buffer) => chunks.push(chunk));
    const timer = setTimeout(() => ffmpeg.kill(), 20000);
    ffmpeg.on('close', () => {
      clearTimeout(timer);
      const jpeg = Buffer.concat(chunks);
      resolve(jpeg.length > 0 ? jpeg : null);
    });
    ffmpeg.on('error', () => resolve(null));
  });
}

export async function snapshotRoutes(app: FastifyInstance) {
  // A picture of an uploaded video, for the guide's preview when a programme
  // or file is selected. Made once and kept beside the item's other files
  // (files/<id>/, removed with the item). Audio-only files have none: 404.
  app.get<{ Params: { id: string } }>('/api/media/:id/thumbnail.jpg', async (request, reply) => {
    const { id } = request.params;
    if (!UUID_RE.test(id)) return reply.code(404).send({ error: 'not found' });
    const cachePath = join(filesDir, id, 'thumb.jpg');
    let jpeg: Buffer | null = await readFile(cachePath).catch(() => null);
    if (!jpeg) {
      const item = await getMediaItem(id);
      if (!item || item.status !== 'ready' || !item.file_path) return reply.code(404).send({ error: 'not found' });
      const at = Math.min(30, Math.max(1, (item.duration_seconds ?? 10) * 0.1));
      jpeg = await grabFrom(join(config.mediaStorageDir, item.file_path), at);
      if (!jpeg) return reply.code(404).send({ error: 'no picture in this file' });
      await mkdir(join(filesDir, id), { recursive: true });
      await writeFile(cachePath, jpeg).catch(() => {});
    }
    return reply.header('content-type', 'image/jpeg').header('cache-control', 'max-age=3600').send(jpeg);
  });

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
