import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { getMediaItem } from '../db/media_items.js';
import { createTvScheduleEntry, deleteTvScheduleEntry, listTvSchedule, updateTvScheduleEntry } from '../db/tv_schedule.js';
import { validateMove, type MoveBody } from './schedule_move.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

interface CreateBody {
  mediaItemId?: string;
  dayOfWeek?: number;
  airDate?: string;
  startTime?: string;
}

// Round-trips so 2026-02-30 is rejected here, not as a Postgres error (500).
function isRealDate(value: string): boolean {
  if (typeof value !== 'string' || !DATE_RE.test(value)) return false;
  const parsed = new Date(`${value}T00:00:00Z`);
  return !Number.isNaN(parsed.getTime()) && parsed.toISOString().slice(0, 10) === value;
}

function validate(body: CreateBody): string | null {
  if (!body.mediaItemId || !UUID_RE.test(body.mediaItemId)) return 'mediaItemId must be a media item id';
  const weekly = body.dayOfWeek !== undefined && body.dayOfWeek !== null;
  const once = body.airDate !== undefined && body.airDate !== null;
  if (weekly === once) return 'give exactly one of dayOfWeek (0 = Sunday .. 6) or airDate (YYYY-MM-DD)';
  if (weekly && !(Number.isInteger(body.dayOfWeek) && body.dayOfWeek! >= 0 && body.dayOfWeek! <= 6)) {
    return 'dayOfWeek must be an integer 0-6 (0 = Sunday)';
  }
  if (once && !isRealDate(body.airDate!)) {
    return 'airDate must be YYYY-MM-DD';
  }
  if (!body.startTime || !TIME_RE.test(body.startTime)) return 'startTime must be HH:MM or HH:MM:SS (24-hour)';
  return null;
}

export async function tvRoutes(app: FastifyInstance) {
  app.get('/api/tv/schedule', async () => listTvSchedule());

  app.post<{ Body: CreateBody }>('/api/tv/schedule', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    const body = request.body ?? {};
    const error = validate(body);
    if (error) return reply.code(400).send({ error });

    const item = await getMediaItem(body.mediaItemId!);
    if (!item) return reply.code(400).send({ error: 'mediaItemId does not exist' });

    const entry = await createTvScheduleEntry({
      mediaItemId: body.mediaItemId!,
      dayOfWeek: body.dayOfWeek ?? null,
      airDate: body.airDate ?? null,
      startTime: body.startTime!,
    });
    return reply.code(201).send(entry);
  });

  // Moving a programme in the guide: a new start, and/or another day or date.
  app.patch<{ Params: { id: string }; Body: MoveBody }>('/api/tv/schedule/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id)) return reply.code(404).send({ error: 'not found' });
    const body = request.body ?? {};
    const error = validateMove(body);
    if (error) return reply.code(400).send({ error });
    const entry = await updateTvScheduleEntry(request.params.id, body);
    if (!entry) return reply.code(404).send({ error: 'not found' });
    return entry;
  });

  app.delete<{ Params: { id: string } }>('/api/tv/schedule/:id', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!UUID_RE.test(request.params.id) || !(await deleteTvScheduleEntry(request.params.id))) {
      return reply.code(404).send({ error: 'not found' });
    }
    return reply.code(204).send();
  });
}
