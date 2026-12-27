import type { FastifyInstance } from 'fastify';
import { pool } from '../db/pool.js';
import { requireMember } from '../pw/auth.js';

export async function pwRoutes(app: FastifyInstance) {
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
}
