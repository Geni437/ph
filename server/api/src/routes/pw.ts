import type { FastifyInstance } from 'fastify';
import { pool } from '../db/pool.js';
import { isAdmin, requireMember } from '../pw/auth.js';
import { getWatchSlots } from '../pw/slots.js';
import { hlsUrlFor, idle, liveByWatch } from '../pw/state.js';
import { classHlsUrl, getClass, liveByClass } from '../pw/classes.js';
import { LookupError } from '../pw/slots.js';

export async function pwRoutes(app: FastifyInstance) {
  // An Academy class right now. The HLS address is only handed out here, to
  // signed-in members who can see the class.
  app.get<{ Params: { id: string } }>('/api/pw/class/:id/live', async (request, reply) => {
    const user = await requireMember(request, reply);
    if (!user) return;
    let row;
    try {
      row = await getClass(request.params.id, user.token);
    } catch (e) {
      if (e instanceof LookupError) return reply.code(503).send({ error: 'Try again shortly' });
      throw e;
    }
    if (!row) return reply.code(404).send({ error: 'Not found' });
    const now = liveByClass.get(row.id) ?? { live: false, speakerName: null, attendees: 0 };
    return { ...now, hlsUrl: now.live ? classHlsUrl(row.id) : null };
  });

  app.get('/api/pw/me/stats', async (request, reply) => {
    const user = await requireMember(request, reply);
    if (!user) return;
    const { rows } = await pool.query(
      `select coalesce(sum(extract(epoch from (ended_at - started_at))) filter (where end_reason in ('ended','handover')), 0) as secs,
              count(distinct watch_id) filter (where end_reason in ('ended','handover')) as watches
         from pw_sessions where member_id = $1`,
      [user.userId],
    );
    return { hoursPrayed: Math.round(Number(rows[0].secs) / 360) / 10, watchesKept: Number(rows[0].watches) };
  });

  app.get<{ Params: { id: string } }>('/api/pw/watch/:id/live', async (request, reply) => {
    const user = await requireMember(request, reply);
    if (!user) return;
    return { ...(liveByWatch.get(request.params.id) ?? idle()), hlsUrl: hlsUrlFor(request.params.id) };
  });

  app.get<{ Params: { id: string } }>('/api/pw/watch/:id/status', async (request, reply) => {
    const user = await requireMember(request, reply);
    if (!user) return;
    if (!(await isAdmin(user))) return reply.code(403).send({ error: 'Admins only' });
    const slots = await getWatchSlots(request.params.id, user.token);
    if (slots.length === 0) return { slots: [] };
    const { rows } = await pool.query(
      `select distinct on (slot_id) slot_id, ended_at, end_reason from pw_sessions
        where slot_id = any($1::uuid[]) order by slot_id, started_at desc`,
      [slots.map((s) => s.id)],
    );
    const last = new Map(rows.map((r) => [r.slot_id as string, r]));
    const now = Date.now();
    return {
      slots: slots.map((s) => ({ slotId: s.id, state: slotStatus(s.startsAt.getTime(), s.endsAt.getTime(), now, last.get(s.id), liveByWatch.get(request.params.id)?.slotId === s.id) })),
    };
  });
}

/** live | done | dropped | not_started | upcoming, per the spec's status rule.
 *  An open session row that this API isn't running (left by a restart) is dropped. */
export function slotStatus(start: number, end: number, now: number, last?: { ended_at: Date | null; end_reason: string | null }, liveHere = false) {
  if (liveHere) return 'live';
  if (last && !last.ended_at) return 'dropped';
  if (last && (last.end_reason === 'ended' || last.end_reason === 'handover')) return 'done';
  if (last && now >= end) return 'dropped';
  if (now < start + 5 * 60_000) return 'upcoming';
  return 'not_started';
}
