import { timingSafeEqual } from 'node:crypto';
import type { FastifyInstance, FastifyReply, FastifyRequest } from 'fastify';
import { config } from '../config.js';
import { pool } from '../db/pool.js';
import { normaliseNumber } from '../reach/registration.js';
import { textsDue, type Reg } from '../reach/texts_due.js';

// What Awaken Reach phones use: the queue of registrations to copy into
// Reach, the automatic texts due for the church phone, and the opt-out
// list. All behind REACH_API_TOKEN (its own key, not the admin's).

export function denied(request: FastifyRequest, reply: FastifyReply): boolean {
  const expected = config.reachApiToken;
  if (!expected) {
    reply.code(503).send({ error: 'Reach API is not configured' });
    return true;
  }
  const match = /^bearer (.+)$/i.exec(request.headers.authorization ?? '');
  const given = Buffer.from(match?.[1] ?? '');
  const want = Buffer.from(expected);
  if (given.length === want.length && timingSafeEqual(given, want)) return false;
  reply.code(401).send({ error: 'Unauthorized' });
  return true;
}

interface Row {
  id: string;
  kind: 'visitor' | 'partner';
  name: string;
  e164: string;
  birth_month: number | null;
  birth_day: number | null;
  welcome_ok: boolean;
  invite_ok: boolean;
  partner_type: 'monthly' | 'once' | null;
  pledge_cents: number | null;
  pledge_day: number | null;
  texts_ok: boolean;
  created_at: Date;
}

const toJson = (r: Row) => ({
  id: r.id,
  kind: r.kind,
  name: r.name,
  e164: r.e164,
  birthMonth: r.birth_month,
  birthDay: r.birth_day,
  welcomeOk: r.welcome_ok,
  inviteOk: r.invite_ok,
  partnerType: r.partner_type,
  pledgeCents: r.pledge_cents,
  pledgeDay: r.pledge_day,
  textsOk: r.texts_ok,
  createdAt: r.created_at.toISOString(),
});

const cols = `id, kind, name, e164, birth_month, birth_day, welcome_ok, invite_ok,
  partner_type, pledge_cents, pledge_day, texts_ok, created_at`;

const UUID = /^[0-9a-f-]{36}$/i;

export async function reachRoutes(app: FastifyInstance) {
  app.get('/api/reach/registrations', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query<Row>(
      `select ${cols} from reach_registrations where imported_at is null order by created_at limit 100`,
    );
    return rows.map(toJson);
  });

  app.post<{ Params: { id: string } }>('/api/reach/registrations/:id/imported', async (request, reply) => {
    if (denied(request, reply)) return;
    if (!UUID.test(request.params.id)) return reply.code(400).send({ error: 'Bad id' });
    await pool.query(
      'update reach_registrations set imported_at = coalesce(imported_at, now()) where id = $1',
      [request.params.id],
    );
    return reply.code(204).send();
  });

  app.get<{ Querystring: { date?: string } }>('/api/reach/texts', async (request, reply) => {
    if (denied(request, reply)) return;
    const date = request.query.date ?? '';
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) return reply.code(400).send({ error: 'date must be YYYY-MM-DD' });
    const regs = await pool.query<Row>(
      `select ${cols} from reach_registrations where created_at > now() - interval '400 days'`,
    );
    const sent = await pool.query<{ key: string }>(
      `select key from reach_texts_sent where sent_at > now() - interval '400 days'`,
    );
    const optouts = await pool.query<{ e164: string }>('select e164 from reach_optouts');
    const list: Reg[] = regs.rows.map((r) => ({
      id: r.id,
      kind: r.kind,
      name: r.name,
      e164: r.e164,
      birthMonth: r.birth_month,
      birthDay: r.birth_day,
      welcomeOk: r.welcome_ok,
      inviteOk: r.invite_ok,
      createdAt: r.created_at,
    }));
    return textsDue(
      list,
      new Set(sent.rows.map((s) => s.key)),
      new Set(optouts.rows.map((o) => o.e164)),
      date,
      new Date(),
    );
  });

  app.post<{ Body: { keys?: unknown } }>('/api/reach/texts/sent', async (request, reply) => {
    if (denied(request, reply)) return;
    const keys = Array.isArray(request.body?.keys)
      ? request.body.keys.filter((k): k is string => typeof k === 'string' && k.length > 0 && k.length <= 200)
      : [];
    // Only the keys this call claimed: a second phone asking for the same
    // key gets nothing back and must not send.
    if (!keys.length) return { claimed: [] };
    const { rows } = await pool.query<{ key: string }>(
      'insert into reach_texts_sent (key) select unnest($1::text[]) on conflict do nothing returning key',
      [keys],
    );
    return { claimed: rows.map((r) => r.key) };
  });

  app.delete<{ Params: { key: string } }>('/api/reach/texts/sent/:key', async (request, reply) => {
    if (denied(request, reply)) return;
    await pool.query('delete from reach_texts_sent where key = $1', [request.params.key]);
    return reply.code(204).send();
  });

  app.get('/api/reach/optouts', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query<{ e164: string }>('select e164 from reach_optouts order by created_at');
    return rows.map((r) => r.e164);
  });

  app.post<{ Body: { e164s?: unknown; source?: unknown } }>('/api/reach/optouts', async (request, reply) => {
    if (denied(request, reply)) return;
    const source = request.body?.source === 'stop' ? 'stop' : 'team';
    const numbers = Array.isArray(request.body?.e164s)
      ? request.body.e164s.map((n) => normaliseNumber(String(n))).filter((n): n is string => n !== null)
      : [];
    if (numbers.length) {
      await pool.query(
        `insert into reach_optouts (e164, source) select unnest($1::text[]), $2 on conflict do nothing`,
        [numbers, source],
      );
    }
    return reply.code(204).send();
  });
}
