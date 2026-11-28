import { rename, stat } from 'node:fs/promises';
import { join } from 'node:path';
import type { FastifyInstance } from 'fastify';
import { Server as TusServer, EVENTS } from '@tus/server';
import { FileStore } from '@tus/file-store';
import { rejectUnlessAuthorized } from '../auth.js';
import { config, uploadsDir, filesDir } from '../config.js';
import { getMediaItem, markMediaItemReady } from '../db/media_items.js';
import { enqueueTranscode, needsTranscode } from '../transcode.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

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
  datastore: new FileStore({ directory: uploadsDir }),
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
});

tusServer.on(EVENTS.POST_FINISH, async (_req, _res, upload) => {
  const mediaItemId = upload.metadata?.mediaItemId;
  if (!mediaItemId) return;

  const uploadedPath = join(uploadsDir, upload.id);
  const originalName = upload.metadata?.filename ?? upload.id;
  const extMatch = /\.[a-zA-Z0-9]+$/.exec(originalName);
  const ext = extMatch ? extMatch[0] : '';
  const finalPath = join(filesDir, `${mediaItemId}${ext}`);

  await rename(uploadedPath, finalPath);
  // tus also writes a `${id}.json` metadata sidecar next to the upload —
  // left behind in uploadsDir intentionally, harmless, useful for debugging.
  const { size } = await stat(finalPath);

  const item = await markMediaItemReady(mediaItemId, {
    filePath: `files/${mediaItemId}${ext}`,
    fileSizeBytes: size,
    mimeType: upload.metadata?.filetype ?? 'application/octet-stream',
  });
  if (item && needsTranscode(item.content_type)) await enqueueTranscode(mediaItemId, finalPath);
});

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
