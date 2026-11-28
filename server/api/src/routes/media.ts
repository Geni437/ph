import type { FastifyInstance } from 'fastify';
import { createMediaItem, getMediaItem, listMediaItems } from '../db/media_items.js';

export async function mediaRoutes(app: FastifyInstance) {
  app.post<{ Body: { title: string; description?: string; category?: string; contentType?: string } }>(
    '/api/media',
    async (request, reply) => {
      const { title, description, category, contentType } = request.body ?? {};
      if (!title) {
        return reply.code(400).send({ error: 'title is required' });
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
