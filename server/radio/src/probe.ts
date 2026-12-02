import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { config } from './config.js';

const run = promisify(execFile);

export interface ProbeResult {
  durationSeconds: number;
  hasVideo: boolean;
  hasAudio: boolean;
}

const cache = new Map<string, ProbeResult>();

export async function probe(path: string): Promise<ProbeResult> {
  const cached = cache.get(path);
  if (cached) return cached;
  const { stdout } = await run(config.ffprobePath, [
    '-v', 'error',
    '-show_entries', 'format=duration:stream=codec_type:stream_disposition=attached_pic',
    '-of', 'json',
    path,
  ]);
  const info = JSON.parse(stdout) as {
    format?: { duration?: string };
    streams?: { codec_type: string; disposition?: { attached_pic?: number } }[];
  };
  const streams = info.streams ?? [];
  const result: ProbeResult = {
    durationSeconds: Number(info.format?.duration ?? 0),
    // An MP3's embedded cover art shows up as a one-frame "video" stream.
    hasVideo: streams.some((s) => s.codec_type === 'video' && !s.disposition?.attached_pic),
    hasAudio: streams.some((s) => s.codec_type === 'audio'),
  };
  cache.set(path, result);
  return result;
}
