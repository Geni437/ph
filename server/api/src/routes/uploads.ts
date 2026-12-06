import { rename, rm, stat } from 'node:fs/promises';
import { join } from 'node:path';
import type { FastifyInstance } from 'fastify';
import { Server as TusServer, EVENTS } from '@tus/server';
import { FileStore } from '@tus/file-store';
import { rejectUnlessAuthorized } from '../auth.js';
import { config, uploadsDir, filesDir } from '../config.js';
import { getMediaItem, markMediaItemReady } from '../db/media_items.js';
import { enqueueTranscode, needsTranscode } from '../transcode.js';
import { pool } from '../db/pool.js';
import { recordDuration } from '../durations.js';
import { removeUpload, sweepStorage } from '../storage_sweep.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// An upload not finished this long after it started is treated as abandoned:
// long enough for a 5GB file on a ~0.5 Mbit/s link, short enough that partial
// files and stuck 'processing' rows don't pile up.
const ABANDONED_AFTER_MS = 48 * 60 * 60 * 1000;

// Resumable upload endpoint for multi-GB sermon/message files over a
// church-office-grade upload connection — hand-rolling chunked upload
// correctly (retries, out-of-order chunks, resume-after-disconnect) is a
// solved problem; tus is the standard protocol for it, so we lean on
// `@tus/server` rather than reinventing it.
//
// A tus upload is created with metadata.mediaItemId pointing at a row
// already created via `POST /api/media` (status: 'processing'). On finish,
// the file is moved out of tus's own upload directory into permanent
// storage and the row flips to 'ready'.
const tusServer = new TusServer({
  path: '/uploads',
  datastore: new FileStore({ directory: uploadsDir, expirationPeriodInMilliseconds: ABANDONED_AFTER_MS }),
  respectForwardedHeaders: true,
  // Found urgent on real deployment: with no limit, a publicly-reachable
  // instance could have its disk filled by anyone (confirmed ~410GB free on
  // the actual box at the time this was found).
  maxSize: config.maxUploadBytes,
  // Without this, an upload with no (or a bogus) mediaItemId completes and
  // its file sits in uploads/ forever with nothing pointing at it.
  onUploadCreate: async (_req, upload) => {
    const mediaItemId = upload.metadata?.mediaItemId;
    if (!mediaItemId || !UUID_RE.test(mediaItemId) || !(await getMediaItem(mediaItemId))) {
      throw { status_code: 400, body: 'metadata.mediaItemId must reference an existing media item\n' };
    }
    return {};
  },
  // Every chunk and status check: an upload whose media item has been deleted
  // in the admin app is removed and refused, so a client still sending it
  // can't bring the file back.
  onIncomingRequest: async (req, uploadId) => {
    if (req.method === 'POST') return;
    let mediaItemId: string | null | undefined;
    try {
      mediaItemId = (await tusServer.datastore.getUpload(uploadId)).metadata?.mediaItemId;
    } catch {
      return; // unknown upload: tus answers 404/410 itself
    }
    if (mediaItemId && UUID_RE.test(mediaItemId) && (await getMediaItem(mediaItemId))) return;
    await removeUpload(uploadId);
    throw { status_code: 404, body: 'The media item of this upload was deleted\n' };
  },
});

tusServer.on(EVENTS.POST_FINISH, async (_req, _res, upload) => {
  const mediaItemId = upload.metadata?.mediaItemId;
  if (!mediaItemId) return;

  const uploadedPath = join(uploadsDir, upload.id);
  // Deleted while its last chunk was arriving: nothing of it may stay.
  if (!(await getMediaItem(mediaItemId))) {
    await removeUpload(upload.id);
    return;
  }
  const originalName = upload.metadata?.filename ?? upload.id;
  const extMatch = /\.[a-zA-Z0-9]+$/.exec(originalName);
  const ext = extMatch ? extMatch[0] : '';
  // An upload for an item that already has a file replaces it ("Replace the
  // file" in the admin app): same row, title and schedule slots. The new file
  // gets its own name, so the radio and TV services (which cache each file's
  // probed length by path) measure it afresh, and the old one is removed.
  const existing = await getMediaItem(mediaItemId);
  const previousPath = existing?.status === 'ready' ? existing.file_path : null;
  const fileName = previousPath ? `${mediaItemId}-${Date.now()}${ext}` : `${mediaItemId}${ext}`;
  const finalPath = join(filesDir, fileName);

  await rename(uploadedPath, finalPath);
  // tus's `${id}.json` record of the upload is no longer needed.
  await removeUpload(upload.id);
  const { size } = await stat(finalPath);

  if (previousPath) {
    await pool.query(
      `update media_items set duration_seconds = null, transcode_status = null where id = $1`,
      [mediaItemId],
    );
    // A replaced file gets a fresh picture in the guide.
    await rm(join(filesDir, mediaItemId, 'thumb.jpg'), { force: true }).catch(() => {});
    if (previousPath !== `files/${fileName}`) {
      await rm(join(config.mediaStorageDir, previousPath), { force: true }).catch(() => {});
    }
  }

  const item = await markMediaItemReady(mediaItemId, {
    filePath: `files/${fileName}`,
    fileSizeBytes: size,
    mimeType: upload.metadata?.filetype ?? 'application/octet-stream',
  });
  if (!item) {
    // Deleted between the check above and now.
    await rm(finalPath, { force: true }).catch(() => {});
    return;
  }
  await recordDuration(mediaItemId, finalPath);
  if (needsTranscode(item.content_type)) await enqueueTranscode(mediaItemId, finalPath);
});

/** Deletes expired partial uploads and fails the media items they belonged
 *  to, then everything in storage that no media item points at. */
export async function sweepAbandonedUploads(): Promise<void> {
  const removed = await tusServer.cleanUpExpiredUploads();
  const orphans = await sweepStorage();
  if (orphans.uploads > 0 || orphans.files > 0) {
    console.log(`[uploads] removed ${orphans.uploads} upload(s) and ${orphans.files} file(s) of deleted items`);
  }
  const { rowCount } = await pool.query(
    `update media_items set status = 'failed', updated_at = now()
     where status = 'processing' and file_path is null
       and created_at < now() - make_interval(secs => $1)`,
    [ABANDONED_AFTER_MS / 1000],
  );
  if (removed > 0 || (rowCount ?? 0) > 0) {
    console.log(`[uploads] removed ${removed} abandoned partial upload(s), failed ${rowCount} item(s)`);
  }
}

export async function uploadRoutes(app: FastifyInstance) {
  // tus uses `application/offset+octet-stream` for chunk PATCHes, which
  // Fastify doesn't know how to parse by default — tell it to pass the
  // raw stream through untouched so @tus/server can read it itself.
  app.addContentTypeParser('application/offset+octet-stream', (_req, payload, done) => {
    done(null, payload);
  });

  app.all('/uploads', (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    reply.hijack();
    tusServer.handle(request.raw, reply.raw);
  });
  app.all('/uploads/*', (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    reply.hijack();
    tusServer.handle(request.raw, reply.raw);
  });
}
