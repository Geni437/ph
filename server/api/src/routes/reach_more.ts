import type { FastifyInstance, FastifyRequest } from 'fastify';
import QRCode from 'qrcode';
import { pool } from '../db/pool.js';
import { backupNow, backupStatus, nightlyBackup, testRecovery } from '../reach/backup.js';
import { codeFor, codeFrom, visitorName } from '../reach/codes.js';
import { normaliseNumber } from '../reach/registration.js';
import { audienceOf, countAfterOptouts, runDueSchedules, type ScheduleRow } from '../reach/schedules.js';
import { addSweepStep } from '../reach/sweeps.js';
import { localDate } from '../reach/texts_due.js';
import { denied } from './reach.js';

// Scheduled texts, outreach teams, check-in codes, Sunday check-ins and
// backups. All behind REACH_API_TOKEN except the check-in QR image.

addSweepStep(runDueSchedules);
addSweepStep(nightlyBackup);

const UUID = /^[0-9a-f-]{36}$/i;
const YMD = /^\d{4}-\d{2}-\d{2}$/;
const by = (request: FastifyRequest) => {
  const v = (name: string) => {
    const h = request.headers[name];
    const s = String((Array.isArray(h) ? h[0] : h) ?? '').trim();
    try {
      return s ? decodeURIComponent(s).slice(0, 120) : null;
    } catch {
      return s.slice(0, 120);
    }
  };
  return { user: v('x-reach-user'), name: v('x-reach-name') };
};

interface ScheduleInput {
  name: string;
  weekday: number | null;
  date: string | null;
  time: string;
  audience: 'visitors' | 'list';
  recipients: { e164: string; name: string }[];
  body: string;
  active: boolean;
}

function parseSchedule(raw: unknown): ScheduleInput | string {
  const b = (raw && typeof raw === 'object' ? raw : {}) as Record<string, unknown>;
  const name = String(b.name ?? '').trim();
  if (name.length < 1 || name.length > 80) return 'Give the schedule a name.';
  const weekday = b.weekday === null || b.weekday === undefined ? null : Number(b.weekday);
  const date = typeof b.date === 'string' && b.date ? b.date : null;
  if ((weekday === null) === (date === null)) return 'Choose a weekday or one date.';
  if (weekday !== null && !(Number.isInteger(weekday) && weekday >= 0 && weekday <= 6)) return 'Bad weekday.';
  if (date !== null && !YMD.test(date)) return 'Bad date.';
  const time = String(b.time ?? '');
  if (!/^([01][0-9]|2[0-3]):[0-5][0-9]$/.test(time)) return 'Choose a time like 08:00.';
  const audience = b.audience === 'visitors' ? 'visitors' : b.audience === 'list' ? 'list' : null;
  if (!audience) return 'Choose who gets it.';
  const body = String(b.body ?? '');
  if (body.trim().length < 1 || body.length > 1000) return 'Write the message.';
  const recipients: { e164: string; name: string }[] = [];
  if (Array.isArray(b.recipients)) {
    if (b.recipients.length > 5000) return 'Too many people.';
    for (const r of b.recipients) {
      const o = (r && typeof r === 'object' ? r : {}) as Record<string, unknown>;
      const e164 = normaliseNumber(String(o.e164 ?? ''));
      if (e164) recipients.push({ e164, name: String(o.name ?? '').slice(0, 120) });
    }
  }
  return { name, weekday, date, time, audience, recipients, body, active: b.active !== false };
}

const scheduleJson = (s: ScheduleRow & { last_run: string | Date | null }) => ({
  id: s.id,
  name: s.name,
  weekday: s.weekday,
  date: s.on_date === null ? null : typeof s.on_date === 'string' ? s.on_date.slice(0, 10) : localDate(s.on_date),
  time: s.at_time,
  audience: s.audience,
  recipients: s.recipients,
  body: s.body,
  active: s.active,
  lastRun: s.last_run === null ? null : typeof s.last_run === 'string' ? s.last_run.slice(0, 10) : s.last_run.toISOString().slice(0, 10),
});

/** The most recent Sunday on or before [today] (YYYY-MM-DD). */
export function lastSunday(today: string): string {
  const d = new Date(`${today}T12:00:00Z`);
  d.setUTCDate(d.getUTCDate() - d.getUTCDay());
  return d.toISOString().slice(0, 10);
}

export async function reachMoreRoutes(app: FastifyInstance) {
  // ---- scheduled texts ----
  app.get('/api/reach/schedules', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query(
      `select s.*, to_char(on_date, 'YYYY-MM-DD') as on_date,
              (select to_char(max(run_date), 'YYYY-MM-DD') from reach_schedule_runs r where r.schedule_id = s.id) as last_run
         from reach_schedules s order by s.created_at`,
    );
    return rows.map(scheduleJson);
  });

  app.post('/api/reach/schedules', async (request, reply) => {
    if (denied(request, reply)) return;
    const s = parseSchedule(request.body);
    if (typeof s === 'string') return reply.code(400).send({ error: s });
    const { rows } = await pool.query<{ id: string }>(
      `insert into reach_schedules (name, weekday, on_date, at_time, audience, recipients, body, active, created_by)
       values ($1, $2, $3, $4, $5, $6, $7, $8, $9) returning id`,
      [s.name, s.weekday, s.date, s.time, s.audience, JSON.stringify(s.recipients), s.body, s.active, by(request).name],
    );
    return { id: rows[0].id };
  });

  app.put<{ Params: { id: string } }>('/api/reach/schedules/:id', async (request, reply) => {
    if (denied(request, reply)) return;
    if (!UUID.test(request.params.id)) return reply.code(400).send({ error: 'Bad id' });
    const s = parseSchedule(request.body);
    if (typeof s === 'string') return reply.code(400).send({ error: s });
    // A changed timetable counts from now, so an edit never fires a missed time.
    const { rowCount } = await pool.query(
      `update reach_schedules set name = $2, weekday = $3, on_date = $4, at_time = $5, audience = $6, recipients = $7,
              body = $8, active = $9, updated_at = now(),
              created_at = case when weekday is distinct from $3 or on_date is distinct from $4::date
                                  or at_time <> $5 then now() else created_at end
        where id = $1`,
      [request.params.id, s.name, s.weekday, s.date, s.time, s.audience, JSON.stringify(s.recipients), s.body, s.active],
    );
    return rowCount ? reply.code(204).send() : reply.code(404).send({ error: 'Not found' });
  });

  app.delete<{ Params: { id: string } }>('/api/reach/schedules/:id', async (request, reply) => {
    if (denied(request, reply)) return;
    if (!UUID.test(request.params.id)) return reply.code(400).send({ error: 'Bad id' });
    await pool.query('delete from reach_schedules where id = $1', [request.params.id]);
    return reply.code(204).send();
  });

  app.get<{ Params: { id: string } }>('/api/reach/schedules/:id/preview', async (request, reply) => {
    if (denied(request, reply)) return;
    if (!UUID.test(request.params.id)) return reply.code(400).send({ error: 'Bad id' });
    const { rows } = await pool.query<ScheduleRow>('select * from reach_schedules where id = $1', [request.params.id]);
    if (!rows[0]) return reply.code(404).send({ error: 'Not found' });
    const items = await audienceOf(pool, rows[0]);
    return { count: await countAfterOptouts(pool, items), sample: items[0]?.body ?? null };
  });

  // ---- teams ----
  app.get('/api/reach/teams', async (request, reply) => {
    if (denied(request, reply)) return;
    const { rows } = await pool.query('select code, name from reach_teams where active order by name');
    return rows;
  });

  app.post<{ Body: { code?: unknown; name?: unknown } }>('/api/reach/teams', async (request, reply) => {
    if (denied(request, reply)) return;
    const code = String(request.body?.code ?? '').trim();
    const name = String(request.body?.name ?? '').trim();
    if (!/^[a-z0-9-]{2,20}$/.test(code)) return reply.code(400).send({ error: 'Use 2–20 small letters, numbers or dashes.' });
    if (name.length < 1 || name.length > 60) return reply.code(400).send({ error: 'Give the team a name.' });
    await pool.query(
      `insert into reach_teams (code, name) values ($1, $2)
       on conflict (code) do update set name = $2, active = true`,
      [code, name],
    );
    return reply.code(204).send();
  });

  app.delete<{ Params: { code: string } }>('/api/reach/teams/:code', async (request, reply) => {
    if (denied(request, reply)) return;
    await pool.query('update reach_teams set active = false where code = $1', [request.params.code]);
    return reply.code(204).send();
  });

  app.get<{ Querystring: { from?: string; to?: string } }>('/api/reach/teams/performance', async (request, reply) => {
    if (denied(request, reply)) return;
    const { from, to } = request.query;
    if (!from || !to || !YMD.test(from) || !YMD.test(to)) return reply.code(400).send({ error: 'from and to must be YYYY-MM-DD' });
    // One row per person per team in the period; visited = checked in on or
    // after the day they registered.
    const { rows } = await pool.query(
      `with regs as (
         select distinct on (team, e164) team, e164,
                (created_at at time zone $3)::date as reg_day
           from reach_registrations
          where team is not null and (created_at at time zone $3)::date between $1::date and $2::date
          order by team, e164, created_at)
       select t.code, t.name,
              count(r.e164)::int as joined,
              count(r.e164) filter (where exists (
                select 1 from reach_checkins c where c.e164 = r.e164 and c.service_date >= r.reg_day))::int as visited
         from reach_teams t left join regs r on r.team = t.code
        where t.active or r.e164 is not null
        group by t.code, t.name order by joined desc, t.name`,
      [from, to, process.env.REACH_TIMEZONE ?? 'Africa/Windhoek'],
    );
    return { total: rows.reduce((n, r) => n + r.joined, 0), teams: rows };
  });

  // ---- check-in codes ----
  app.post<{ Body: { e164?: unknown; name?: unknown } }>('/api/reach/codes', async (request, reply) => {
    if (denied(request, reply)) return;
    const e164 = normaliseNumber(String(request.body?.e164 ?? ''));
    if (!e164) return reply.code(400).send({ error: 'Bad number' });
    return { code: await codeFor(pool, e164, String(request.body?.name ?? '')) };
  });

  // Public: the QR picture of a check-in code (shown on the welcome page).
  app.get<{ Params: { file: string } }>('/checkin/:file', async (request, reply) => {
    const m = /^([A-Z0-9]{6})\.svg$/.exec(request.params.file);
    const code = m ? codeFrom(m[1]) : null;
    const known = code ? (await pool.query('select 1 from reach_codes where code = $1', [code])).rows[0] : null;
    if (!code || !known) return reply.code(404).send({ error: 'Not found' });
    const svg = await QRCode.toString(`AWAKEN:${code}`, { type: 'svg', margin: 2, errorCorrectionLevel: 'M' });
    return reply
      .header('content-type', 'image/svg+xml')
      .header('cache-control', 'public, max-age=86400')
      .send(svg);
  });

  // ---- Sunday check-in ----
  app.post<{ Body: { code?: unknown; e164?: unknown; name?: unknown } }>('/api/reach/checkins', async (request, reply) => {
    if (denied(request, reply)) return;
    let e164: string | null = null;
    let name = String(request.body?.name ?? '').trim().slice(0, 80);
    let code: string | null = null;
    if (request.body?.code !== undefined && request.body?.code !== null && request.body?.code !== '') {
      code = codeFrom(String(request.body.code));
      const found = code
        ? (await pool.query<{ e164: string; name: string }>('select e164, name from reach_codes where code = $1', [code])).rows[0]
        : null;
      if (!found) return reply.code(404).send({ error: 'This code is not one of ours.' });
      e164 = found.e164;
      name = name || found.name;
    } else {
      e164 = normaliseNumber(String(request.body?.e164 ?? ''));
      if (!e164) return reply.code(400).send({ error: 'Bad number' });
    }
    if (!name) {
      const reg = await pool.query<{ name: string }>(
        'select name from reach_registrations where e164 = $1 order by created_at desc limit 1',
        [e164],
      );
      name = reg.rows[0]?.name ?? visitorName(e164);
    }
    const today = localDate(new Date());
    const who = by(request);
    const client = await pool.connect();
    try {
      await client.query('begin');
      // One check-in per person per service, even with two scanners at once.
      await client.query('select pg_advisory_xact_lock(hashtext($1))', [`checkin:${today}:${e164}`]);
      const first = await client.query<{ at: Date }>(
        'select at from reach_checkins where service_date = $1 and e164 = $2 and not repeat order by at limit 1',
        [today, e164],
      );
      const repeat = !!first.rows[0];
      const made = await client.query<{ at: Date }>(
        `insert into reach_checkins (service_date, e164, name, code, by_user, by_name, repeat)
         values ($1, $2, $3, $4, $5, $6, $7) returning at`,
        [today, e164, name, code, who.user, who.name, repeat],
      );
      await client.query('commit');
      const count = Number((await pool.query(
        'select count(distinct e164) from reach_checkins where service_date = $1', [today],
      )).rows[0].count);
      return {
        status: repeat ? 'repeat' : 'checked_in',
        name,
        e164,
        at: (repeat ? first.rows[0].at : made.rows[0].at).toISOString(),
        count,
      };
    } catch (err) {
      await client.query('rollback').catch(() => {});
      throw err;
    } finally {
      client.release();
    }
  });

  app.get('/api/reach/checkins/today', async (request, reply) => {
    if (denied(request, reply)) return;
    const today = localDate(new Date());
    const count = Number((await pool.query(
      'select count(distinct e164) from reach_checkins where service_date = $1', [today],
    )).rows[0].count);
    const last = (await pool.query<{ name: string; at: Date; repeat: boolean }>(
      'select name, at, repeat from reach_checkins where service_date = $1 order by at desc limit 1', [today],
    )).rows[0];
    return {
      date: today,
      count,
      last: last ? { name: last.name, at: last.at.toISOString(), status: last.repeat ? 'repeat' : 'checked_in' } : null,
    };
  });

  app.get<{ Querystring: { date?: string } }>('/api/reach/checkins/summary', async (request, reply) => {
    if (denied(request, reply)) return;
    const date = request.query.date ?? '';
    if (!YMD.test(date)) return reply.code(400).send({ error: 'date must be YYYY-MM-DD' });
    const count = Number((await pool.query(
      'select count(distinct e164) from reach_checkins where service_date = $1', [date],
    )).rows[0].count);
    return { date, count };
  });

  app.get('/api/reach/attendance/last-sunday', async (request, reply) => {
    if (denied(request, reply)) return;
    const date = lastSunday(localDate(new Date()));
    const count = Number((await pool.query(
      'select count(distinct e164) from reach_checkins where service_date = $1', [date],
    )).rows[0].count);
    return { date, count };
  });

  // ---- backups ----
  app.get('/api/reach/backup', async (request, reply) => {
    if (denied(request, reply)) return;
    return backupStatus(pool);
  });

  app.post('/api/reach/backup', async (request, reply) => {
    if (denied(request, reply)) return;
    try {
      return await backupNow(pool);
    } catch (err) {
      request.log.error({ err }, 'reach backup failed');
      return reply.code(500).send({ error: 'The backup did not finish. Check the server.' });
    }
  });

  app.post('/api/reach/backup/test', async (request, reply) => {
    if (denied(request, reply)) return;
    try {
      return await testRecovery(pool);
    } catch (err) {
      request.log.error({ err }, 'reach recovery test failed');
      const message = String((err as Error).message ?? '');
      return reply.code(message === 'No backup yet' ? 409 : 500)
        .send({ error: message === 'No backup yet' ? 'There is no backup to test yet.' : 'The recovery test did not finish.' });
    }
  });
}
