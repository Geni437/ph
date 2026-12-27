import { createHash } from 'node:crypto';
import type { FastifyInstance, FastifyRequest } from 'fastify';
import { pool } from '../db/pool.js';
import { codeFor } from '../reach/codes.js';
import { parseRegistration } from '../reach/registration.js';
import { welcomePage } from '../reach/welcome_page.js';

// The public QR welcome page and its registration endpoint. No auth on
// purpose: anyone at church scans the code. A honeypot field and a small
// per-IP limit keep bots out (only real submissions count, and the default
// is generous because a whole congregation shares the church Wi-Fi); the same number within 24 hours updates the
// earlier registration instead of adding another.

const limit = Number(process.env.WELCOME_RATE_LIMIT ?? 60);
const windowMs = 60 * 60 * 1000;
const seen = new Map<string, number[]>();

function ipHash(request: FastifyRequest): string {
  const header = request.headers['cf-connecting-ip'];
  const ip = (Array.isArray(header) ? header[0] : header) ?? request.ip;
  const salt = new Date().toISOString().slice(0, 10);
  return createHash('sha256').update(`${salt}:${ip}`).digest('hex').slice(0, 32);
}

function overLimit(key: string, now: number): boolean {
  const recent = (seen.get(key) ?? []).filter((t) => now - t < windowMs);
  if (recent.length) seen.set(key, recent);
  else seen.delete(key);
  return recent.length >= limit;
}

/** Counts one submission against the limit (typos that fail checks don't). */
function record(key: string, now: number) {
  const recent = seen.get(key) ?? [];
  recent.push(now);
  seen.set(key, recent);
  if (seen.size > 5000) {
    for (const [k, v] of seen) if (!v.some((t) => now - t < windowMs)) seen.delete(k);
  }
}

export async function welcomeRoutes(app: FastifyInstance) {
  app.get('/welcome', async (_request, reply) => {
    reply
      .header('content-type', 'text/html; charset=utf-8')
      .header('cache-control', 'public, max-age=300')
      .header('x-frame-options', 'DENY')
      .send(welcomePage);
  });

  app.post('/api/welcome', async (request, reply) => {
    const hash = ipHash(request);
    if (overLimit(hash, Date.now())) return reply.code(429).send({ error: 'Too many tries. Please wait a little.' });

    const body = (request.body ?? {}) as Record<string, unknown>;
    const parsed = parseRegistration(body);
    const firstName = String(body.name ?? '').trim().split(/\s+/)[0] || 'friend';
    // A filled honeypot looks like success to the bot, but nothing is kept.
    if (typeof body.website === 'string' && body.website.trim() !== '') {
      record(hash, Date.now());
      return reply.code(201).send({ id: null, firstName });
    }
    if (!parsed.ok) return reply.code(400).send({ error: parsed.error });
    record(hash, Date.now());
    const r = parsed.value;
    // An outreach team's QR link (/welcome?team=north) credits that team.
    const teamCode = typeof body.team === 'string' && /^[a-z0-9-]{2,20}$/.test(body.team) ? body.team : null;
    const team = teamCode
      ? (await pool.query<{ code: string }>('select code from reach_teams where code = $1 and active', [teamCode])).rows[0]?.code ?? null
      : null;
    const values = [
      r.kind, r.name, r.e164, r.birthMonth, r.birthDay, r.welcomeOk, r.inviteOk,
      r.partnerType, r.pledgeCents, r.pledgeDay, r.textsOk, hash,
    ];

    const recent = await pool.query<{ id: string }>(
      `select id from reach_registrations
        where e164 = $1 and created_at > now() - interval '24 hours'
        order by created_at desc limit 1`,
      [r.e164],
    );
    let id: string;
    if (recent.rows[0]) {
      id = recent.rows[0].id;
      await pool.query(
        `update reach_registrations set kind = $2, name = $3, birth_month = $5, birth_day = $6,
                welcome_ok = $7, invite_ok = $8, partner_type = $9, pledge_cents = $10, pledge_day = $11,
                texts_ok = $12, ip_hash = $13, team = coalesce($14, team), updated_at = now(), imported_at = null
          where id = $1 and e164 = $4`,
        [id, ...values, team],
      );
    } else {
      const made = await pool.query<{ id: string }>(
        `insert into reach_registrations
           (kind, name, e164, birth_month, birth_day, welcome_ok, invite_ok,
            partner_type, pledge_cents, pledge_day, texts_ok, ip_hash, team)
         values ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13) returning id`,
        [...values, team],
      );
      id = made.rows[0].id;
    }
    const checkinCode = await codeFor(pool, r.e164, r.name);
    return reply.code(201).send({ id, firstName: r.name.split(' ')[0], checkinCode });
  });
}
