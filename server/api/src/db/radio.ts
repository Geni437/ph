import { pool } from './pool.js';

export interface RadioScheduleEntry {
  id: string;
  title: string;
  description: string | null;
  media_item_id: string | null;
  is_live: boolean;
  day_of_week: number | null;
  air_date: string | null;
  start_time: string;
  duration_minutes: number | null;
  created_at: string;
  /** The recording's title and length, for recorded entries. */
  media_title: string | null;
  duration_seconds: number | null;
}

const SELECT = `
  select s.id, s.title, s.description, s.media_item_id, s.is_live, s.day_of_week,
         to_char(s.air_date, 'YYYY-MM-DD') as air_date, to_char(s.start_time, 'HH24:MI:SS') as start_time,
         s.duration_minutes, s.created_at, m.title as media_title, m.duration_seconds
  from radio_schedule s left join media_items m on m.id = s.media_item_id`;

export async function listRadioSchedule(): Promise<RadioScheduleEntry[]> {
  const { rows } = await pool.query<RadioScheduleEntry>(
    `${SELECT} order by s.air_date nulls first, s.day_of_week, s.start_time`,
  );
  return rows;
}

export async function createRadioScheduleEntry(input: {
  title: string;
  description: string | null;
  mediaItemId: string | null;
  isLive: boolean;
  dayOfWeek: number | null;
  airDate: string | null;
  startTime: string;
  durationMinutes: number | null;
}): Promise<RadioScheduleEntry> {
  const { rows } = await pool.query<{ id: string }>(
    `insert into radio_schedule (title, description, media_item_id, is_live, day_of_week, air_date, start_time, duration_minutes)
     values ($1, $2, $3, $4, $5, $6, $7, $8) returning id`,
    [
      input.title, input.description, input.mediaItemId, input.isLive,
      input.dayOfWeek, input.airDate, input.startTime, input.durationMinutes,
    ],
  );
  const created = await pool.query<RadioScheduleEntry>(`${SELECT} where s.id = $1`, [rows[0].id]);
  return created.rows[0];
}

export async function deleteRadioScheduleEntry(id: string): Promise<boolean> {
  const { rowCount } = await pool.query(`delete from radio_schedule where id = $1`, [id]);
  return (rowCount ?? 0) > 0;
}

export interface RadioNow {
  kind: 'live' | 'studio' | 'scheduled' | 'rotation' | 'off';
  title: string;
  media_item_id: string | null;
  schedule_id: string | null;
  started_at: string;
  updated_at: string;
  follow_studio: boolean;
}

export async function getRadioNow(): Promise<RadioNow | null> {
  const { rows } = await pool.query<RadioNow>(
    `select n.kind, n.title, n.media_item_id, n.schedule_id, n.started_at, n.updated_at, s.follow_studio
     from radio_now n cross join radio_settings s where n.id = 1 and s.id = 1`,
  );
  return rows[0] ?? null;
}

export async function setFollowStudio(followStudio: boolean): Promise<void> {
  await pool.query(`update radio_settings set follow_studio = $1, updated_at = now() where id = 1`, [followStudio]);
}
