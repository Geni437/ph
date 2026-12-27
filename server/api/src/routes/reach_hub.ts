import type { FastifyInstance, FastifyRequest } from 'fastify';
import { pool } from '../db/pool.js';
import { isStopText, parseTextRegistration } from '../reach/inbound.js';
import { normaliseNumber } from '../reach/registration.js';
import { runReachSweep } from '../reach/sweeps.js';
import { denied } from './reach.js';

// The church phone hub: texts the team queues for the church phone to send,
// what the church phone receives (the shared inbox), and its status. Team
// phones say who they are with X-Reach-User / X-Reach-Name; the token is the
// team's, so who sees which conversation is decided in the app.

const UUID = /^[0-9a-f-]{36}$/i;
const header = (request: FastifyRequest, name: string): string | null => {
  const v = request.headers[name];
  const s = (Array.isArray(v) ? v[0] : v) ?? '';
  if (!s.trim()) return null;
  try {
    return decodeURIComponent(s.trim()).slice(0, 120);
  } catch {
    return s.trim().slice(0, 120);
  }
};
const who = (request: FastifyRequest) => ({
  user: header(request, 'x-reach-user'),
  name: header(request, 'x-reach-name'),
});

interface OutRow {
  id: string;
  e164: string;
  name: string;
  body: string;
  state: string;
  error: string | null;
  from_user: string | null;
  from_name: string | null;
  reply_to: string | null;
  created_at: Date;
  updated_at: Date;
}
const outJson = (r: OutRow) => ({
  id: r.id,
  e164: r.e164,
  name: r.name,
  body: r.body,
  state: r.state,
  error: r.error,
  fromUser: r.from_user,
  fromName: r.from_name,
  replyTo: r.reply_to,
  createdAt: r.created_at.toISOString(),
  updatedAt: r.updated_at.toISOString(),
});
const outCols = 'id, e164, name, body, state, error, from_user, from_name, reply_to, created_at, updated_at';

export interface OutItem {
  e164: string;
  name: string;
  body: string;
}

/** Queues texts for the church phone, leaving out opted-out numbers. */
export async function queueTexts(
  items: OutItem[],
  from: { user: string | null; name: string | null },
  extra: { replyTo?: string | null; scheduleId?: string | null } = {},
): Promise<{ queued: number; skipped: number; ids: string[] }> {
  if (!items.length) return { queued: 0, skipped: 0, ids: [] };
  const optouts = await pool.query<{ e164: string }>(
    'select e164 from reach_optouts where e164 = any($1::text[])',
    [items.map((i) => i.e164)],
  );
  const stopped = new Set(optouts.rows.map((r) => r.e164));
  const keep = items.filter((i) => !stopped.has(i.e164));
  if (!keep.length) return { queued: 0, skipped: items.length, ids: [] };
  const { rows } = await pool.query<{ id: string }>(
    `insert into reach_outbox (e164, name, body, from_user, from_name, reply_to, schedule_id)
     select e, n, b, $4, $5, $6, $7 from unnest($1::text[], $2::text[], $3::text[]) as t(e, n, b)
     returning id`,
    [keep.map((i) => i.e164), keep.map((i) => i.name), keep.map((i) => i.body), from.user, from.name,
      extra.replyTo ?? null, extra.scheduleId ?? null],
  );
  return { queued: rows.length, skipped: items.length - keep.length, ids: rows.map((r) => r.id) };
}

function parseItems(raw: unknown): OutItem[] | null {
  if (!Array.isArray(raw) || raw.length > 2000) return null;
  const items: OutItem[] = [];
  for (const it of raw) {
    const o = (it && typeof it === 'object' ? it : {}) as Record<string, unknown>;
    const e164 = normaliseNumber(String(o.e164 ?? ''));
    const body = String(o.body ?? '');
    if (!e164 || body.trim().length < 1 || body.length > 2000) return null;
    items.push({ e164, name: String(o.name ?? '').slice(0, 120), body });
  }
  return items;
}

/** Saves a text registration like the welcome page does (same number in 24 h updates it). */
async function saveTextRegistration(e164: string, body: string): Promise<boolean> {
  const r = parseTextRegistration(body);
  if (!r) return false;
  const partner = r.kind === 'partner';
  const values = [
    r.kind, r.name, e164, r.yes, r.yes, partner ? 'monthly' : null, r.pledgeCents, r.pledgeDay, partner && r.yes,
  ];
  const recent = await pool.query<{ id: string }>(
    `select id from reach_registrations where e164 = $1 and created_at > now() - interval '24 hours'
      order by created_at desc limit 1`,
    [e164],
  );
  if (recent.rows[0]) {
    await pool.query(
      `update reach_registrations set kind = $2, name = $3, welcome_ok = $5, invite_ok = $6, partner_type = $7,
              pledge_cents = $8, pledge_day = $9, texts_ok = $10, updated_at = now(), imported_at = null
        where id = $1 and e164 = $4`,
      [recent.rows[0].id, ...values],
    );
  } else {
    await pool.query(
      `insert into reach_registrations
         (kind, name, e164, welcome_ok, invite_ok, partner_type, pledge_cents, pledge_day, texts_ok)
       values ($1,$2,$3,$4,$5,$6,$7,$8,$9)`,
      values,
    );
  }
  return true;
}

export async function reachHubRoutes(app: FastifyInstance) {
  // ---- outbox ----
  app.post<{ Body: { items?: unknown; replyTo?: unknown } }>('/api/reach/outbox', async (request, reply) => {
    if (denied(request, reply)) return;
    const items = parseItems(request.body?.items);
    if (!items) return reply.code(400).send({ error: 'Each text needs a valid number and a message.' });
    const replyTo = typeof request.body?.replyTo === 'string' ? normaliseNumber(request.body.replyTo) : null;
    return queueTexts(items, who(request), { replyTo });
  });

  app.get<{ Querystring: { state?: string } }>('/api/reach/outbox', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query<OutRow>(
      `select ${outCols} from reach_outbox where state in ('queued', 'sending', 'failed')
        order by created_at desc limit 200`,
    );
    return rows.map(outJson);
  });

  app.get<{ Params: { e164: string } }>('/api/reach/outbox/for/:e164', async (request, reply) => {
    if (denied(request, reply)) return;
    const e164 = normaliseNumber(request.params.e164);
    if (!e164) return reply.code(400).send({ error: 'Bad number' });
    const { rows } = await pool.query<OutRow>(
      `select ${outCols} from reach_outbox where e164 = $1 and state not in ('cancelled', 'skipped')
        order by created_at desc limit 200`,
      [e164],
    );
    return rows.map(outJson);
  });

  app.delete<{ Params: { id: string } }>('/api/reach/outbox/:id', async (request, reply) => {
    if (denied(request, reply)) return;
    if (!UUID.test(request.params.id)) return reply.code(400).send({ error: 'Bad id' });
    const { rowCount } = await pool.query(
      `update reach_outbox set state = 'cancelled', updated_at = now() where id = $1 and state = 'queued'`,
      [request.params.id],
    );
    return rowCount ? reply.code(204).send() : reply.code(409).send({ error: 'Only a text still waiting can be cancelled.' });
  });

  app.post<{ Body: { limit?: unknown } }>('/api/reach/outbox/claim', async (request, reply) => {
    if (denied(request, reply)) return;
    const limit = Math.min(Math.max(Number(request.body?.limit) || 10, 1), 50);
    const client = await pool.connect();
    try {
      await client.query('begin');
      // A STOP that came in after the text was queued wins.
      await client.query(
        `update reach_outbox o set state = 'skipped', error = 'Opted out', updated_at = now()
          where o.state = 'queued' and exists (select 1 from reach_optouts s where s.e164 = o.e164)`,
      );
      const { rows } = await client.query<OutRow>(
        `update reach_outbox set state = 'sending', claimed_at = now(), updated_at = now()
          where id in (select id from reach_outbox where state = 'queued' order by created_at
                        for update skip locked limit $1)
          returning ${outCols}`,
        [limit],
      );
      await client.query('commit');
      return rows.map((r) => ({ id: r.id, e164: r.e164, name: r.name, body: r.body }));
    } catch (err) {
      await client.query('rollback').catch(() => {});
      throw err;
    } finally {
      client.release();
    }
  });

  app.post<{ Body: { id?: unknown; state?: unknown; error?: unknown } }>('/api/reach/outbox/result', async (request, reply) => {
    if (denied(request, reply)) return;
    const id = String(request.body?.id ?? '');
    const state = String(request.body?.state ?? '');
    if (!UUID.test(id) || !['sent', 'failed', 'unconfirmed'].includes(state)) {
      return reply.code(400).send({ error: 'Bad result' });
    }
    const error = typeof request.body?.error === 'string' ? request.body.error.slice(0, 300) : null;
    await pool.query(
      `update reach_outbox set state = $2, error = $3, updated_at = now()
        where id = $1 and state in ('sending', 'unconfirmed')`,
      [id, state, error],
    );
    return reply.code(204).send();
  });

  // ---- phone status ----
  app.post<{ Body: Record<string, unknown> }>('/api/reach/phone/status', async (request, reply) => {
    if (denied(request, reply)) return;
    const b = request.body ?? {};
    const battery = Number.isInteger(b.battery) && (b.battery as number) >= 0 && (b.battery as number) <= 100
      ? (b.battery as number) : null;
    const network = ['wifi', 'mobile', 'none'].includes(String(b.network)) ? String(b.network) : 'none';
    await pool.query(
      `insert into reach_phone_status (id, battery, charging, network, sim_ready, carrier, pending, app_version, last_seen)
       values (1, $1, $2, $3, $4, $5, $6, $7, now())
       on conflict (id) do update set battery = $1, charging = $2, network = $3, sim_ready = $4, carrier = $5,
         pending = $6, app_version = $7, last_seen = now()`,
      [battery, b.charging === true, network, b.simReady === true, String(b.carrier ?? '').slice(0, 60),
        Math.max(0, Number(b.pending) || 0), String(b.appVersion ?? '').slice(0, 40)],
    );
    return reply.code(204).send();
  });

  app.get('/api/reach/phone/status', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query(
      `select s.*, (select count(*)::int from reach_outbox where state = 'queued') as queued
         from reach_phone_status s where id = 1`,
    );
    const s = rows[0];
    if (!s) return reply.send('null');
    return {
      battery: s.battery,
      charging: s.charging,
      network: s.network,
      simReady: s.sim_ready,
      carrier: s.carrier,
      pending: s.pending,
      appVersion: s.app_version,
      lastSeen: (s.last_seen as Date).toISOString(),
      queued: s.queued,
    };
  });

  // ---- inbox ----
  app.post<{ Body: { e164?: unknown; body?: unknown; receivedAt?: unknown } }>('/api/reach/inbox', async (request, reply) => {
    if (denied(request, reply)) return;
    const e164 = normaliseNumber(String(request.body?.e164 ?? ''));
    const body = String(request.body?.body ?? '').slice(0, 2000);
    const ms = Number(request.body?.receivedAt);
    if (!e164 || !Number.isFinite(ms)) return reply.code(400).send({ error: 'Bad message' });
    const receivedAt = new Date(ms > 0 ? ms : Date.now());
    const stop = isStopText(body);
    const inserted = await pool.query<{ id: string }>(
      `insert into reach_inbox (e164, body, received_at, kind) values ($1, $2, $3, $4)
       on conflict (e164, received_at, body) do nothing returning id`,
      [e164, body, receivedAt, stop ? 'stop' : parseTextRegistration(body) ? 'registration' : null],
    );
    // A retried post (the phone lost the answer) changes nothing.
    if (!inserted.rows[0]) return { id: null, stop, registered: false };
    if (stop) {
      await pool.query(
        `insert into reach_optouts (e164, source) values ($1, 'stop') on conflict do nothing`,
        [e164],
      );
    }
    const registered = !stop && (await saveTextRegistration(e164, body));
    return { id: inserted.rows[0].id, stop, registered };
  });

  app.get('/api/reach/inbox', async (request, reply) => {
    if (denied(request, reply)) return;
    const { user } = who(request);
    const { rows } = await pool.query(
      `with t as (
         select e164, count(*)::int as count, max(received_at) as last_at,
                (array_agg(body order by received_at desc))[1] as last_body
           from reach_inbox group by e164)
       select t.*, a.user_id as assigned_to, a.user_name as assigned_name,
              (select count(*)::int from reach_inbox i where i.e164 = t.e164
                 and i.received_at > coalesce(r.read_at, '-infinity')) as unread
         from t
         left join reach_inbox_assign a on a.e164 = t.e164
         left join reach_inbox_reads r on r.e164 = t.e164 and r.user_id = $1
        order by t.last_at desc limit 500`,
      [user ?? ''],
    );
    return rows.map((r) => ({
      e164: r.e164,
      lastBody: r.last_body,
      lastAt: (r.last_at as Date).toISOString(),
      count: r.count,
      unread: r.unread,
      assignedTo: r.assigned_to ?? null,
      assignedName: r.assigned_name ?? null,
    }));
  });

  app.get<{ Params: { e164: string } }>('/api/reach/inbox/:e164', async (request, reply) => {
    if (denied(request, reply)) return;
    const e164 = normaliseNumber(request.params.e164);
    if (!e164) return reply.code(400).send({ error: 'Bad number' });
    const { rows } = await pool.query<{ id: string; body: string; received_at: Date }>(
      'select id, body, received_at from reach_inbox where e164 = $1 order by received_at desc limit 300',
      [e164],
    );
    return rows.map((r) => ({ id: r.id, body: r.body, receivedAt: r.received_at.toISOString() }));
  });

  app.post<{ Params: { e164: string } }>('/api/reach/inbox/:e164/read', async (request, reply) => {
    if (denied(request, reply)) return;
    const e164 = normaliseNumber(request.params.e164);
    const { user } = who(request);
    if (!e164 || !user) return reply.code(400).send({ error: 'Bad request' });
    await pool.query(
      `insert into reach_inbox_reads (e164, user_id, read_at) values ($1, $2, now())
       on conflict (e164, user_id) do update set read_at = now()`,
      [e164, user],
    );
    return reply.code(204).send();
  });

  app.post<{ Params: { e164: string }; Body: { userId?: unknown; userName?: unknown } }>(
    '/api/reach/inbox/:e164/assign',
    async (request, reply) => {
      if (denied(request, reply)) return;
      const e164 = normaliseNumber(request.params.e164);
      if (!e164) return reply.code(400).send({ error: 'Bad number' });
      const userId = typeof request.body?.userId === 'string' && request.body.userId ? request.body.userId.slice(0, 120) : null;
      if (!userId) {
        await pool.query('delete from reach_inbox_assign where e164 = $1', [e164]);
      } else {
        await pool.query(
          `insert into reach_inbox_assign (e164, user_id, user_name) values ($1, $2, $3)
           on conflict (e164) do update set user_id = $2, user_name = $3, updated_at = now()`,
          [e164, userId, String(request.body?.userName ?? '').slice(0, 120)],
        );
      }
      return reply.code(204).send();
    },
  );

  // Tests only: run the background sweep now.
  if (process.env.NODE_ENV === 'test') {
    app.post('/api/reach/_sweep', async (request, reply) => {
      if (denied(request, reply)) return;
      await runReachSweep(pool);
      return reply.code(204).send();
    });
  }
}
