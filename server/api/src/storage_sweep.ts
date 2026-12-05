import { readdir, readFile, rm, stat } from 'node:fs/promises';
import { join } from 'node:path';
import { filesDir, uploadsDir } from './config.js';
import { pool } from './db/pool.js';

// Anything deleted in the admin app must be gone from the server, and nothing
// an upload leaves behind may pile up on the media box's disk. Deleting an
// item removes its files at once where it can; this sweep catches the rest:
// files the radio or TV still had open at the time (Windows refuses to delete
// an open file), partial uploads for items that no longer exist, and files a
// finished upload produced for an item deleted while it was arriving.

const UUID_PREFIX = /^([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})/i;

/** A stored file of an existing item that its row doesn't point at is only
 *  removed once it is this old: a finishing upload's file exists a moment
 *  before its row points at it. Files of deleted items go at once. */
export const ORPHAN_AFTER_MS = 10 * 60 * 1000;

interface TusRecord {
  id: string;
  metadata?: Record<string, string | null>;
}

async function tusRecords(): Promise<TusRecord[]> {
  const names = await readdir(uploadsDir).catch(() => [] as string[]);
  const records: TusRecord[] = [];
  for (const name of names.filter((n) => n.endsWith('.json'))) {
    try {
      const record = JSON.parse(await readFile(join(uploadsDir, name), 'utf8')) as TusRecord;
      records.push({ ...record, id: name.slice(0, -'.json'.length) });
    } catch {
      // Half-written or not ours: leave it.
    }
  }
  return records;
}

/** Removes a tus upload's data file and its `.json` record; false if either is still there. */
export async function removeUpload(uploadId: string): Promise<boolean> {
  let removed = true;
  for (const path of [join(uploadsDir, uploadId), join(uploadsDir, `${uploadId}.json`)]) {
    await rm(path, { force: true }).catch(() => {
      removed = false;
    });
  }
  return removed;
}

/** Removes every upload (partial or finished) belonging to a media item. */
export async function removeUploadsFor(mediaItemId: string): Promise<void> {
  for (const record of await tusRecords()) {
    if (record.metadata?.mediaItemId === mediaItemId) await removeUpload(record.id);
  }
}

/** One pass over storage; returns what it removed (for the log). */
export async function sweepStorage(now = Date.now()): Promise<{ uploads: number; files: number }> {
  const { rows } = await pool.query<{ id: string; file_path: string | null }>(`select id, file_path from media_items`);
  const ids = new Set(rows.map((r) => r.id.toLowerCase()));
  const paths = new Set(rows.filter((r) => r.file_path).map((r) => r.file_path!.replace(/\\/g, '/')));

  let uploads = 0;
  for (const record of await tusRecords()) {
    const itemId = record.metadata?.mediaItemId;
    if (itemId && ids.has(itemId.toLowerCase())) continue;
    if (await removeUpload(record.id)) uploads++;
  }

  let files = 0;
  for (const name of await readdir(filesDir).catch(() => [] as string[])) {
    const id = UUID_PREFIX.exec(name)?.[1]?.toLowerCase();
    if (!id) continue; // not something this API wrote
    const path = join(filesDir, name);
    const info = await stat(path).catch(() => null);
    if (!info) continue;
    // files/<id>/ holds an item's transcoded copies; files/<id>[-<n>].<ext> its upload.
    const used = info.isDirectory() ? ids.has(id) : paths.has(`files/${name}`);
    if (used) continue;
    // Its item still exists: an older file it replaced, or one it is about to
    // point at (a finishing upload), so only once it is clearly not the latter.
    if (ids.has(id) && now - info.mtimeMs < ORPHAN_AFTER_MS) continue;
    const gone = await rm(path, { recursive: true, force: true }).then(() => true, () => false);
    if (gone) files++;
  }
  return { uploads, files };
}
