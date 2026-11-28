import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { createMediaItem, getMediaItem, listMediaItems } from '../db/media_items.js';

// Mirrors media_items' content_type check constraint (db/init/001_init.sql,
// 002_add_radio_track_content_type.sql, 003_add_tv_schedule.sql) — validated here too so a bad value
// fails with a 400, not a raw Postgres check-constraint violation (500).
const VALID_CONTENT_TYPES = ['sermon', 'message', 'other', 'radio_track', 'tv_filler'];

export async function mediaRoutes(app: FastifyInstance) {
  app.post<{ Body: { title: string; description?: string; category?: string; contentType?: string } }>(
    '/api/media',
    async (request, reply) => {
      if (rejectUnlessAuthorized(request, reply)) return;
      const { title, description, category, contentType } = request.body ?? {};
      if (!title) {
        return reply.code(400).send({ error: 'title is required' });
      }
      if (contentType !== undefined && !VALID_CONTENT_TYPES.includes(contentType)) {
        return reply.code(400).send({
          error: `contentType must be one of: ${VALID_CONTENT_TYPES.join(', ')}`,
        });
      }
      const item = await createMediaItem({ title, description, category, contentType });
      return reply.code(201).send(item);
    },
  );

  app.get('/api/media', async () => {
    return listMediaItems();
  });

  app.get<{ Params: { id: string } }>('/api/media/:id', async (request, reply) => {
    const item = await getMediaItem(request.params.id);
    if (!item) return reply.code(404).send({ error: 'not found' });
    return item;
  });
}
