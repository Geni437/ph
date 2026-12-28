import { rm } from 'node:fs/promises';
import { join } from 'node:path';
import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { config, filesDir } from '../config.js';
import {
  createMediaItem,
  deleteMediaItem,
  getMediaItem,
  listMediaItems,
  mediaItemUsage,
  setMediaOrder,
  updateMediaItem,
} from '../db/media_items.js';
import { getTvSection, nextOrderInSection } from '../db/tv_sections.js';
import { removeUploadsFor } from '../storage_sweep.js';

// Mirrors media_items' content_type check constraint (db/init/001, 002, 003, 006, 013) —
// validated here too so a bad value fails with a 400, not a raw Postgres
// check-constraint violation (500).
const VALID_CONTENT_TYPES = ['sermon', 'message', 'other', 'radio_track', 'tv_filler', 'jingle', 'study'];
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Removes an item's stored file and its transcoded copies (files/<id>/). */
export async function removeStoredFiles(id: string, filePath: string | null): Promise<void> {
  if (filePath) await rm(join(config.mediaStorageDir, filePath), { force: true });
  await rm(join(filesDir, id), { recursive: true, force: true });
}

export async function mediaRoutes(app: FastifyInstance) {
  app.post<{ Body: { title: string; description?: string; category?: string; contentType?: string; speechCleanup?: boolean; sectionId?: string } }>(
    '/api/media',
    async (request, reply) => {
      if (rejectUnlessAuthorized(request, reply)) return;
      const { title, description, category, contentType, speechCleanup, sectionId } = request.body ?? {};
      if (!title) {
        return reply.code(400).send({ error: 'title is required' });
      }
      if (speechCleanup !== undefined && typeof speechCleanup !== 'boolean') {
        return reply.code(400).send({ error: 'speechCleanup must be true or false' });
      }
      if (contentType !== undefined && !VALID_CONTENT_TYPES.includes(contentType)) {
        return reply.code(400).send({
          error: `contentType must be one of: ${VALID_CONTENT_TYPES.join(', ')}`,
        });
      }
      if (sectionId !== undefined) {
        // An upload into a TV section joins the end of the playlist there.
        if (typeof sectionId !== 'string' || !UUID_RE.test(sectionId) || !(await getTvSection(sectionId))) {
          return reply.code(400).send({ error: 'sectionId must be an existing TV section' });
        }
        const item = await createMediaItem({
          title, description, category, contentType: 'tv_filler', speechCleanup,
          sectionId, sortOrder: await nextOrderInSection(sectionId),
        });
        return reply.code(201).send(item);
      }
      const item = await createMediaItem({ title, description, category, contentType, speechCleanup });
      return reply.code(201).send(item);
    },
  );

  app.get('/api/media', async () => {
    return listMediaItems();
  });

  app.get<{ Params: { id: string } }>('/api/media/:id', async (request, reply) => {
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    const item = await getMediaItem(request.params.id);
    if (!item) return reply.code(404).send({ error: 'not found' });
    return item;
  });

  // Rename, describe, or move to another type (e.g. a radio track becomes TV filler).
  app.patch<{ Params: { id: string }; Body: { title?: string; description?: string | null; contentType?: string; speechCleanup?: boolean; sectionId?: string; tvFixed?: boolean } }>(
    '/api/media/:id',
    async (request, reply) => {
      if (rejectUnlessAuthorized(request, reply)) return;
      if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
      const { title, description, contentType, speechCleanup, sectionId, tvFixed } = request.body ?? {};
      if (speechCleanup !== undefined && typeof speechCleanup !== 'boolean') {
        return reply.code(400).send({ error: 'speechCleanup must be true or false' });
      }
      if (tvFixed !== undefined && typeof tvFixed !== 'boolean') {
        return reply.code(400).send({ error: 'tvFixed must be true or false' });
      }
      if (title !== undefined && (typeof title !== 'string' || !title.trim())) {
        return reply.code(400).send({ error: 'title is required' });
      }
      if (contentType !== undefined && !VALID_CONTENT_TYPES.includes(contentType)) {
        return reply.code(400).send({ error: `contentType must be one of: ${VALID_CONTENT_TYPES.join(', ')}` });
      }
      if (sectionId !== undefined && (typeof sectionId !== 'string' || !UUID_RE.test(sectionId) || !(await getTvSection(sectionId)))) {
        return reply.code(400).send({ error: 'sectionId must be an existing TV section' });
      }
      const item = await updateMediaItem(request.params.id, {
        title: title?.trim().slice(0, 500),
        description: description === undefined ? undefined : description?.trim() || null,
        contentType: sectionId ? 'tv_filler' : contentType,
        speechCleanup,
        tvFixed,
        section: sectionId ? { id: sectionId, sortOrder: await nextOrderInSection(sectionId) } : undefined,
      });
      if (!item) return reply.code(404).send({ error: 'not found' });
      return item;
    },
  );

  // Where an item is scheduled or queued, shown before deleting it.
  app.get<{ Params: { id: string } }>('/api/media/:id/usage', async (request, reply) => {
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    return mediaItemUsage(request.params.id);
  });

  // Deletes the item, its file and transcoded copies, and every schedule entry
  // and queued play that used it.
  app.delete<{ Params: { id: string } }>('/api/media/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    const item = await deleteMediaItem(request.params.id);
    if (!item) return reply.code(404).send({ error: 'not found' });
    // An upload still running for it is stopped too (its next chunk is refused).
    await removeUploadsFor(item.id);
    try {
      await removeStoredFiles(item.id, item.file_path);
    } catch (error) {
      // The row is gone either way; a file still open (e.g. airing right now)
      // is removed by the storage sweep once it is free.
      request.log.warn({ err: error, id: item.id }, 'media file not removed yet');
    }
    return reply.code(204).send();
  });

  // The play or list order of radio tracks, TV fillers or jingles: ids in order.
  app.put<{ Body: { ids?: string[] } }>('/api/media/order', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const ids = request.body?.ids;
    if (!Array.isArray(ids) || ids.length > 1000 || !ids.every((id) => typeof id === 'string' && UUID_RE.test(id))) {
      return reply.code(400).send({ error: 'ids must be a list of media item ids' });
    }
    await setMediaOrder(ids);
    return reply.code(204).send();
  });
}
