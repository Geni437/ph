import { gzipSync } from 'node:zlib';
import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { config } from '../config.js';
import {
  createTvSection,
  deleteTvSection,
  listTvSections,
  renameTvSection,
  setTvSectionOrder,
} from '../db/tv_sections.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function cleanName(name: unknown): string | null {
  if (typeof name !== 'string') return null;
  const trimmed = name.trim().slice(0, 80);
  return trimmed || null;
}

// The TV playlist's sections (Sermons, Testimonies, ...) and its plan.
export async function tvSectionRoutes(app: FastifyInstance) {
  app.get('/api/tv/sections', async () => listTvSections());

  app.post<{ Body: { name?: string } }>('/api/tv/sections', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const name = cleanName(request.body?.name);
    if (!name) return reply.code(400).send({ error: 'name is required' });
    return reply.code(201).send(await createTvSection(name));
  });

  app.patch<{ Params: { id: string }; Body: { name?: string } }>('/api/tv/sections/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    const name = cleanName(request.body?.name);
    if (!name) return reply.code(400).send({ error: 'name is required' });
    const section = await renameTvSection(request.params.id, name);
    if (!section) return reply.code(404).send({ error: 'not found' });
    return section;
  });

  app.put<{ Body: { ids?: string[] } }>('/api/tv/sections/order', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const ids = request.body?.ids;
    if (!Array.isArray(ids) || ids.length > 200 || !ids.every((id) => typeof id === 'string' && UUID_RE.test(id))) {
      return reply.code(400).send({ error: 'ids must be a list of section ids' });
    }
    await setTvSectionOrder(ids);
    return reply.code(204).send();
  });

  app.delete<{ Params: { id: string } }>('/api/tv/sections/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    const result = await deleteTvSection(request.params.id);
    if (result === 'missing') return reply.code(404).send({ error: 'not found' });
    if (result === 'not-empty') {
      return reply.code(409).send({ error: 'Move or delete the videos in this section first' });
    }
    return reply.code(204).send();
  });

  // What the playlist airs on one local day, worked out by the TV service.
  app.get<{ Querystring: { day?: string } }>('/api/tv/plan', async (request, reply) => {
    const day = request.query.day ?? '';
    if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) return reply.code(400).send({ error: 'day must be YYYY-MM-DD' });
    let res: Response;
    try {
      res = await fetch(`${config.tvStatusUrl}/plan?day=${day}`, { signal: AbortSignal.timeout(8000) });
    } catch {
      return reply.code(503).send({ error: "The TV channel isn't running" });
    }
    const body = Buffer.from(await res.arrayBuffer());
    reply.code(res.status).type('application/json');
    // Compressed here: this crosses the server's small uplink to the admin.
    if (/\bgzip\b/.test(String(request.headers['accept-encoding'] ?? '')) && body.length > 1024) {
      return reply.header('content-encoding', 'gzip').header('vary', 'accept-encoding').send(gzipSync(body));
    }
    return reply.send(body);
  });
}
