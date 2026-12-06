import { execFile } from 'node:child_process';
import { join } from 'node:path';
import { promisify } from 'node:util';
import { config } from './config.js';
import { pool } from './db/pool.js';

const run = promisify(execFile);

// Every file's length is measured as soon as it lands, so the admin's
// programme guide can draw each item at its real length before it has ever
// aired (the radio and TV services used to be the only ones to measure it,
// the first time they played it).

export async function probeDurationSeconds(absolutePath: string): Promise<number | null> {
  try {
    const { stdout } = await run(config.ffprobePath, [
      '-v', 'error', '-show_entries', 'format=duration', '-of', 'default=noprint_wrappers=1:nokey=1', absolutePath,
    ], { windowsHide: true });
    const seconds = Number(stdout.trim());
    return Number.isFinite(seconds) && seconds > 0 ? Math.round(seconds) : null;
  } catch {
    return null;
  }
}

export async function recordDuration(mediaItemId: string, absolutePath: string): Promise<void> {
  const seconds = await probeDurationSeconds(absolutePath);
  if (seconds === null) return;
  await pool.query(`update media_items set duration_seconds = $2, updated_at = now() where id = $1`, [mediaItemId, seconds]);
}

/** Measures ready files that predate this (or whose measuring failed). */
export async function backfillDurations(): Promise<void> {
  const { rows } = await pool.query<{ id: string; file_path: string }>(
    `select id, file_path from media_items
     where status = 'ready' and file_path is not null and duration_seconds is null
     order by created_at desc limit 500`,
  );
  for (const row of rows) {
    await recordDuration(row.id, join(config.mediaStorageDir, row.file_path));
  }
  if (rows.length > 0) console.log(`[durations] measured ${rows.length} file(s)`);
}
