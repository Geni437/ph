import type { Pool } from 'pg';
import { queueTexts, type OutItem } from '../routes/reach_hub.js';
import { localDate } from './texts_due.js';

const timeZone = process.env.REACH_TIMEZONE ?? 'Africa/Windhoek';

/** HH:MM in church time. */
export function localTime(at: Date): string {
  return at.toLocaleTimeString('en-GB', { timeZone, hour: '2-digit', minute: '2-digit', hour12: false });
}

/** 0 = Sunday, for a YYYY-MM-DD date. */
export const weekdayOf = (ymd: string) => new Date(`${ymd}T12:00:00Z`).getUTCDay();

export interface ScheduleRow {
  id: string;
  name: string;
  weekday: number | null;
  on_date: string | Date | null;
  at_time: string;
  audience: 'visitors' | 'list';
  recipients: { e164: string; name: string }[];
  body: string;
  active: boolean;
  created_at: Date;
}

const ymd = (d: string | Date | null) =>
  d === null ? null : typeof d === 'string' ? d.slice(0, 10) : d.toISOString().slice(0, 10);

/**
 * Whether [s] has an occurrence today ([today], church time) whose time has
 * come by [now]. A schedule saved after today's time waits for the next one.
 */
export function dueToday(s: ScheduleRow, today: string, now: Date): boolean {
  if (!s.active) return false;
  if (s.weekday !== null ? s.weekday !== weekdayOf(today) : ymd(s.on_date) !== today) return false;
  if (localTime(now) < s.at_time) return false;
  const savedDay = localDate(s.created_at);
  return savedDay < today || (savedDay === today && localTime(s.created_at) <= s.at_time);
}

const firstName = (name: string) => name.trim().split(/\s+/)[0] || 'friend';
export const OPT_OUT_LINE = 'Reply STOP to opt out.';
/** The text for one person; every scheduled text tells people how to stop. */
export const fill = (body: string, name: string) => {
  const text = body.replace(/\{name\}/g, firstName(name)).trimEnd();
  return /\bSTOP\b/i.test(text) ? text : `${text}\n${OPT_OUT_LINE}`;
};

/** Who the schedule would text now, before opt-outs. */
export async function audienceOf(pool: Pool, s: ScheduleRow): Promise<OutItem[]> {
  let people: { e164: string; name: string }[];
  if (s.audience === 'visitors') {
    const { rows } = await pool.query<{ e164: string; name: string }>(
      `select distinct on (e164) e164, name from reach_registrations
        where kind = 'visitor' and (welcome_ok or invite_ok)
        order by e164, created_at desc`,
    );
    people = rows;
  } else {
    people = Array.isArray(s.recipients) ? s.recipients : [];
  }
  return people.map((p) => ({ e164: p.e164, name: p.name, body: fill(s.body, p.name) }));
}

export async function countAfterOptouts(pool: Pool, items: OutItem[]): Promise<number> {
  if (!items.length) return 0;
  const { rows } = await pool.query<{ n: number }>(
    `select count(distinct e)::int as n from unnest($1::text[]) e where e not in (select e164 from reach_optouts)`,
    [items.map((i) => i.e164)],
  );
  return rows[0].n;
}

/** Sweep step: queues every schedule due now, once per occurrence. */
export async function runDueSchedules(pool: Pool, now: Date) {
  const today = localDate(now);
  const { rows } = await pool.query<ScheduleRow>(
    `select *, to_char(on_date, 'YYYY-MM-DD') as on_date from reach_schedules where active`,
  );
  for (const s of rows) {
    if (!dueToday(s, today, now)) continue;
    const key = `schedule:${s.id}:${today}`;
    const claimed = await pool.query(
      `insert into reach_schedule_runs (key, schedule_id, run_date) values ($1, $2, $3)
       on conflict do nothing returning key`,
      [key, s.id, today],
    );
    if (!claimed.rows[0]) continue;
    const items = await audienceOf(pool, s);
    const result = await queueTexts(items, { user: null, name: `Scheduled: ${s.name}` }, { scheduleId: s.id });
    await pool.query('update reach_schedule_runs set queued = $2 where key = $1', [key, result.queued]);
  }
}
