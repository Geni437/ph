import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { config } from '../config.js';
import { getMediaItem } from '../db/media_items.js';
import {
  createRadioScheduleEntry,
  deleteRadioScheduleEntry,
  enqueueRadio,
  getRadioNow,
  listRadioQueue,
  listRadioSchedule,
  removeFromRadioQueue,
  setFollowStudio,
  setRadioQueueOrder,
  updateRadioScheduleEntry,
} from '../db/radio.js';
import { validateMove, type MoveBody } from './schedule_move.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
// server/radio rewrites radio_now at least this often while it runs; older than
// this means the station isn't running.
const STALE_MS = 2 * 60 * 1000;

interface CreateBody {
  title?: string;
  description?: string | null;
  mediaItemId?: string | null;
  isLive?: boolean;
  dayOfWeek?: number | null;
  airDate?: string | null;
  startTime?: string;
  durationMinutes?: number | null;
}

function isRealDate(value: string): boolean {
  if (typeof value !== 'string' || !DATE_RE.test(value)) return false;
  const parsed = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value;
}

function validate(body: CreateBody): string | null {
  if (typeof body.title !== 'string' || !body.title.trim()) return 'title is required';
  const isLive = body.isLive === true;
  if (isLive && body.mediaItemId) return 'a live entry has no mediaItemId';
  if (!isLive && (!body.mediaItemId || !UUID_RE.test(body.mediaItemId))) {
    return 'a recorded entry needs mediaItemId';
  }
  const weekly = body.dayOfWeek !== undefined && body.dayOfWeek !== null;
  const once = body.airDate !== undefined && body.airDate !== null;
  if (weekly === once) return 'give exactly one of dayOfWeek (0 = Sunday .. 6) or airDate (YYYY-MM-DD)';
  if (weekly && !(Number.isInteger(body.dayOfWeek) && body.dayOfWeek! >= 0 && body.dayOfWeek! <= 6)) {
    return 'dayOfWeek must be an integer 0-6 (0 = Sunday)';
  }
  if (once && !isRealDate(body.airDate!)) return 'airDate must be YYYY-MM-DD';
  if (!body.startTime || !TIME_RE.test(body.startTime)) return 'startTime must be HH:MM or HH:MM:SS (24-hour)';
  const minutes = body.durationMinutes;
  if (minutes !== undefined && minutes !== null && !(Number.isInteger(minutes) && minutes >= 1 && minutes <= 1440)) {
    return 'durationMinutes must be 1-1440';
  }
  if (isLive && (minutes === undefined || minutes === null)) return 'a live entry needs durationMinutes';
  return null;
}

export async function radioRoutes(app: FastifyInstance) {
  app.get('/api/radio/schedule', async () => listRadioSchedule());

  app.post<{ Body: CreateBody }>('/api/radio/schedule', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const body = request.body ?? {};
    const error = validate(body);
    if (error) return reply.code(400).send({ error });
    if (body.mediaItemId && !(await getMediaItem(body.mediaItemId))) {
      return reply.code(400).send({ error: 'mediaItemId does not exist' });
    }
    const entry = await createRadioScheduleEntry({
      // Long file names (sermon and video titles) are kept, never refused.
      title: body.title!.trim().slice(0, 500),
      description: body.description?.trim() || null,
      mediaItemId: body.isLive ? null : body.mediaItemId!,
      isLive: body.isLive === true,
      dayOfWeek: body.dayOfWeek ?? null,
      airDate: body.airDate ?? null,
      startTime: body.startTime!,
      durationMinutes: body.durationMinutes ?? null,
    });
    return reply.code(201).send(entry);
  });

  // Moving (or, for a live slot, resizing) a programme in the guide.
  app.patch<{ Params: { id: string }; Body: MoveBody & { durationMinutes?: number } }>(
    '/api/radio/schedule/:id',
    async (request, reply) => {
      if (rejectUnlessAuthorized(request, reply)) return;
      if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
      const body = request.body ?? {};
      const minutes = body.durationMinutes;
      if (minutes !== undefined && !(Number.isInteger(minutes) && minutes >= 1 && minutes <= 1440)) {
        return reply.code(400).send({ error: 'durationMinutes must be 1-1440' });
      }
      const error = minutes !== undefined && body.startTime === undefined && body.dayOfWeek == null && body.airDate == null
        ? null
        : validateMove(body);
      if (error) return reply.code(400).send({ error });
      const entry = await updateRadioScheduleEntry(request.params.id, body);
      if (!entry) return reply.code(404).send({ error: 'not found' });
      return entry;
    },
  );

  app.delete<{ Params: { id: string } }>('/api/radio/schedule/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id) || !(await deleteRadioScheduleEntry(request.params.id))) {
      return reply.code(404).send({ error: 'not found' });
    }
    return reply.code(204).send();
  });

  // What's on air now, and where to listen. Public: the Members App polls it.
  app.get('/api/radio/now', async () => {
    const now = await getRadioNow();
    const running = now !== null && Date.now() - Date.parse(now.updated_at) < STALE_MS;
    return {
      kind: running ? now!.kind : 'off',
      title: running ? now!.title : '',
      mediaItemId: running ? now!.media_item_id : null,
      scheduleId: running ? now!.schedule_id : null,
      startedAt: running ? now!.started_at : null,
      nextTitle: running ? now!.next_title : null,
      followStudio: now?.follow_studio ?? false,
      listenUrl: config.liveHlsBase ? `${config.liveHlsBase}/hls/radio/channel/index.m3u8` : null,
    };
  });

  // "Play next": tracks queued from the studio, played before the rotation.
  app.get('/api/radio/queue', async () => listRadioQueue());

  app.post<{ Body: { mediaItemId?: string } }>('/api/radio/queue', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const id = request.body?.mediaItemId;
    if (!id || !UUID_RE.test(id)) return reply.code(400).send({ error: 'mediaItemId is required' });
    const item = await getMediaItem(id);
    if (!item || item.status !== 'ready') return reply.code(400).send({ error: 'that file is not ready to play' });
    await enqueueRadio(id);
    return reply.code(201).send(await listRadioQueue());
  });

  app.delete<{ Params: { id: string } }>('/api/radio/queue/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id) || !(await removeFromRadioQueue(request.params.id))) {
      return reply.code(404).send({ error: 'not found' });
    }
    return reply.code(204).send();
  });

  app.put<{ Body: { ids?: string[] } }>('/api/radio/queue/order', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const ids = request.body?.ids;
    if (!Array.isArray(ids) || !ids.every((id) => typeof id === 'string' && UUID_RE.test(id))) {
      return reply.code(400).send({ error: 'ids must be a list of queue entry ids' });
    }
    await setRadioQueueOrder(ids);
    return reply.code(204).send();
  });

  // The cartwall, relayed to server/radio's local control port (not public).
  const radioControl = process.env.RADIO_CONTROL_URL ?? 'http://127.0.0.1:8003';
  const relay = async (path: string, init: RequestInit, reply: import('fastify').FastifyReply) => {
    try {
      const res = await fetch(`${radioControl}${path}`, init);
      return reply.code(res.status).send(await res.json());
    } catch {
      return reply.code(503).send({ error: "The radio station isn't running." });
    }
  };
  app.get('/api/radio/cart', async (_request, reply) => relay('/cart', { method: 'GET' }, reply));
  app.post<{ Body: { mediaItemId?: string } }>('/api/radio/cart', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const id = request.body?.mediaItemId;
    if (!id || !UUID_RE.test(id)) return reply.code(400).send({ error: 'mediaItemId is required' });
    return relay('/cart', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ mediaItemId: id }),
    }, reply);
  });
  app.post('/api/radio/cart/stop', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    return relay('/cart/stop', { method: 'POST' }, reply);
  });

  app.put<{ Body: { followStudio?: boolean } }>('/api/radio/settings', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (typeof request.body?.followStudio !== 'boolean') {
      return reply.code(400).send({ error: 'followStudio must be true or false' });
    }
    await setFollowStudio(request.body.followStudio);
    return { followStudio: request.body.followStudio };
  });
}
