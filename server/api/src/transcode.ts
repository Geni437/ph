import { execFile, spawn } from 'node:child_process';
import { mkdir, readdir, rm } from 'node:fs/promises';
import { constants, setPriority } from 'node:os';
import { join } from 'node:path';
import { promisify } from 'node:util';
import { config, filesDir } from './config.js';
import { pool } from './db/pool.js';

// Uploads arrive as whatever the camera produced (the first real one: 4K,
// 8.1 Mbit/s), far above what a modest uplink carries (~0.65 Mbit/s measured). Each video is
// re-encoded once into an adaptive HLS ladder: the player picks the rung the
// viewer's path can sustain, starts after one short segment, and seeks
// segment by segment instead of needing a full-file cache fill. Segments are
// immutable, so Cloudflare can keep them and serve repeat viewers itself.
const RUNGS = [
  { height: 240, videoKbps: 200 },
  { height: 360, videoKbps: 400 },
  { height: 720, videoKbps: 1000 },
];
const AUDIO_KBPS = 64;
const SEGMENT_SECONDS = 4;

const run = promisify(execFile);

interface Job {
  mediaItemId: string;
  sourcePath: string;
}

const queue: Job[] = [];
let busy = false;

async function setStatus(id: string, status: string, hlsPath?: string): Promise<void> {
  await pool.query(
    `update media_items set transcode_status = $2, hls_path = coalesce($3, hls_path), updated_at = now() where id = $1`,
    [id, status, hlsPath ?? null],
  );
}

async function probe(path: string): Promise<{ height: number; hasAudio: boolean; duration: number } | null> {
  const { stdout } = await run(config.ffprobePath, [
    '-v', 'error',
    '-show_entries', 'format=duration:stream=codec_type,height:stream_disposition=attached_pic',
    '-of', 'json', path,
  ]);
  const info = JSON.parse(stdout) as {
    format?: { duration?: string };
    streams?: { codec_type: string; height?: number; disposition?: { attached_pic?: number } }[];
  };
  const streams = info.streams ?? [];
  const video = streams.find((s) => s.codec_type === 'video' && !s.disposition?.attached_pic);
  if (!video?.height) return null;
  return {
    height: video.height,
    hasAudio: streams.some((s) => s.codec_type === 'audio'),
    duration: Number(info.format?.duration ?? 0),
  };
}

function ffmpegArgs(sourcePath: string, sourceHeight: number, hasAudio: boolean): string[] {
  // Never upscale; always keep the lowest rung so the slowest path still plays.
  const rungs = RUNGS.filter((r, i) => i === 0 || r.height <= sourceHeight);
  const split = `[0:v]split=${rungs.length}${rungs.map((_, i) => `[s${i}]`).join('')};`
    + rungs.map((r, i) => `[s${i}]scale=-2:${r.height}[v${i}]`).join(';');
  const args = ['-hide_banner', '-loglevel', 'error', '-nostdin', '-y', '-i', sourcePath, '-filter_complex', split];
  rungs.forEach((r, i) => {
    args.push(
      '-map', `[v${i}]`,
      `-c:v:${i}`, 'libx264', `-b:v:${i}`, `${r.videoKbps}k`,
      `-maxrate:v:${i}`, `${Math.round(r.videoKbps * 1.2)}k`, `-bufsize:v:${i}`, `${r.videoKbps * 2}k`,
    );
  });
  if (hasAudio) rungs.forEach(() => args.push('-map', 'a:0'));
  args.push(
    '-preset', 'veryfast', '-profile:v', 'main', '-pix_fmt', 'yuv420p',
    '-sc_threshold', '0', '-force_key_frames', `expr:gte(t,n_forced*${SEGMENT_SECONDS})`,
    ...(hasAudio ? ['-c:a', 'aac', '-b:a', `${AUDIO_KBPS}k`, '-ac', '2', '-ar', '44100'] : []),
    '-f', 'hls', '-hls_time', String(SEGMENT_SECONDS), '-hls_playlist_type', 'vod',
    '-hls_flags', 'independent_segments',
    '-hls_segment_filename', 'v%v/seg_%04d.ts',
    '-master_pl_name', 'master.m3u8',
    '-var_stream_map', rungs.map((_, i) => (hasAudio ? `v:${i},a:${i}` : `v:${i}`)).join(' '),
    'v%v/index.m3u8',
  );
  return args;
}

async function transcode(job: Job): Promise<void> {
  let info: Awaited<ReturnType<typeof probe>>;
  try {
    info = await probe(job.sourcePath);
  } catch (error) {
    // Not "skipped": a missing FFPROBE_PATH or unreadable file must show up
    // as a failure, not masquerade as an audio-only upload.
    console.error(`[transcode] ${job.mediaItemId} probe failed`, error);
    await setStatus(job.mediaItemId, 'failed');
    return;
  }
  if (!info) {
    // Audio-only (or unreadable) uploads are already small enough to stream as-is.
    await setStatus(job.mediaItemId, 'skipped');
    return;
  }
  await setStatus(job.mediaItemId, 'processing');
  // Each run gets its own directory: every file in it is served as immutable,
  // so a re-run (restart mid-job, manual reset) must never rewrite a path a
  // cache may already hold. Older runs are removed once this one is live.
  const runId = Date.now().toString(36);
  const hlsRoot = join(filesDir, job.mediaItemId, 'hls');
  const outDir = join(hlsRoot, runId);
  await mkdir(outDir, { recursive: true });

  const started = Date.now();
  const ffmpeg = spawn(config.ffmpegPath, ffmpegArgs(job.sourcePath, info.height, info.hasAudio), {
    cwd: outDir,
    stdio: ['ignore', 'ignore', 'pipe'],
  });
  // Below normal, so the 24/7 channel's real-time encode on the same box wins.
  if (ffmpeg.pid) {
    try {
      setPriority(ffmpeg.pid, constants.priority.PRIORITY_BELOW_NORMAL);
    } catch {
      // not fatal
    }
  }
  let errors = '';
  ffmpeg.stderr!.on('data', (chunk: Buffer) => {
    errors = (errors + chunk.toString()).slice(-2000);
  });
  const code: number | null = await new Promise((resolve) => ffmpeg.on('close', resolve));
  if (code !== 0) {
    console.error(`[transcode] ${job.mediaItemId} failed (code ${code}): ${errors.trim()}`);
    await rm(outDir, { recursive: true, force: true }).catch(() => {});
    await setStatus(job.mediaItemId, 'failed');
    return;
  }
  await setStatus(job.mediaItemId, 'ready', `files/${job.mediaItemId}/hls/${runId}/master.m3u8`);
  await pruneOldRuns(hlsRoot, runId);
  await pool.query(
    `update media_items set duration_seconds = coalesce(duration_seconds, $2) where id = $1`,
    [job.mediaItemId, Math.round(info.duration)],
  );
  const seconds = ((Date.now() - started) / 1000).toFixed(0);
  console.log(`[transcode] ${job.mediaItemId} ready in ${seconds}s (${info.duration.toFixed(0)}s of ${info.height}p source)`);
}

// A viewer who started the previous run keeps fetching its segments, so a
// superseded run stays until it's older than this; pruned after each job and at
// startup.
const OLD_RUN_GRACE_MS = 6 * 60 * 60 * 1000;

async function pruneOldRuns(hlsRoot: string, keepRunId: string): Promise<void> {
  // The grace runs from when the old runs were *replaced*, i.e. the keep run's
  // creation (run ids are base-36 timestamps), not from their own age: a run
  // re-encoded weeks after upload is old, yet may be mid-playback right now.
  if (Date.now() - parseInt(keepRunId, 36) <= OLD_RUN_GRACE_MS) return;
  let entries: string[];
  try {
    entries = await readdir(hlsRoot);
  } catch {
    return;
  }
  for (const entry of entries) {
    if (entry !== keepRunId) await rm(join(hlsRoot, entry), { recursive: true, force: true }).catch(() => {});
  }
}

async function drain(): Promise<void> {
  if (busy) return;
  busy = true;
  try {
    for (let job = queue.shift(); job; job = queue.shift()) {
      try {
        await transcode(job);
      } catch (error) {
        console.error(`[transcode] ${job.mediaItemId} errored`, error);
        await setStatus(job.mediaItemId, 'failed').catch(() => {});
      }
    }
  } finally {
    busy = false;
  }
}

/** Radio tracks, TV filler and jingles are never played by the members' apps
 * directly (radio and the TV channel encode their own output; jingles play in
 * the admin studio), so they're not re-encoded. */
export function needsTranscode(contentType: string): boolean {
  return !['radio_track', 'tv_filler', 'jingle'].includes(contentType);
}

export async function enqueueTranscode(mediaItemId: string, sourcePath: string): Promise<void> {
  await setStatus(mediaItemId, 'pending');
  queue.push({ mediaItemId, sourcePath });
  void drain();
}

/** Picks up uploads from before this existed, and jobs a restart interrupted. */
export async function resumeTranscodes(): Promise<void> {
  const { rows } = await pool.query<{ id: string; file_path: string }>(
    `select id, file_path from media_items
     where status = 'ready' and file_path is not null and content_type not in ('radio_track', 'tv_filler', 'jingle')
       and (transcode_status is null or transcode_status in ('pending', 'processing'))
     order by created_at asc`,
  );
  for (const row of rows) {
    await enqueueTranscode(row.id, join(config.mediaStorageDir, row.file_path));
  }
  if (rows.length > 0) console.log(`[transcode] queued ${rows.length} existing upload(s)`);

  const live = await pool.query<{ id: string; hls_path: string }>(
    `select id, hls_path from media_items where hls_path is not null`,
  );
  for (const row of live.rows) {
    const runId = /\/hls\/([^/]+)\/master\.m3u8$/.exec(row.hls_path)?.[1];
    if (runId) await pruneOldRuns(join(filesDir, row.id, 'hls'), runId);
  }
}
