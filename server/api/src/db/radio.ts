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
  next_title: string | null;
}

export async function getRadioNow(): Promise<RadioNow | null> {
  const { rows } = await pool.query<RadioNow>(
    `select n.kind, n.title, n.media_item_id, n.schedule_id, n.started_at, n.updated_at, n.next_title, s.follow_studio
     from radio_now n cross join radio_settings s where n.id = 1 and s.id = 1`,
  );
  return rows[0] ?? null;
}

export async function setFollowStudio(followStudio: boolean): Promise<void> {
  await pool.query(`update radio_settings set follow_studio = $1, updated_at = now() where id = 1`, [followStudio]);
}

export interface RadioQueueEntry {
  id: string;
  media_item_id: string;
  title: string;
  duration_seconds: number | null;
  position: number;
}

export async function listRadioQueue(): Promise<RadioQueueEntry[]> {
  const { rows } = await pool.query<RadioQueueEntry>(
    `select q.id, q.media_item_id, m.title, m.duration_seconds, q.position
     from radio_queue q join media_items m on m.id = q.media_item_id
     order by q.position, q.created_at`,
  );
  return rows;
}

/** Adds to the end of "play next". */
export async function enqueueRadio(mediaItemId: string): Promise<void> {
  await pool.query(
    `insert into radio_queue (media_item_id, position)
     select $1, coalesce(max(position), 0) + 1 from radio_queue`,
    [mediaItemId],
  );
}

export async function removeFromRadioQueue(id: string): Promise<boolean> {
  const { rowCount } = await pool.query(`delete from radio_queue where id = $1`, [id]);
  return (rowCount ?? 0) > 0;
}

export async function setRadioQueueOrder(ids: string[]): Promise<void> {
  await pool.query(
    `update radio_queue q set position = o.position
     from unnest($1::uuid[]) with ordinality as o(id, position)
     where q.id = o.id`,
    [ids],
  );
}

/** Moves or resizes a programme entry. */
export async function updateRadioScheduleEntry(
  id: string,
  input: { dayOfWeek?: number | null; airDate?: string | null; startTime?: string; durationMinutes?: number },
): Promise<RadioScheduleEntry | null> {
  const moveDay = input.dayOfWeek !== undefined || input.airDate !== undefined;
  const { rowCount } = await pool.query(
    `update radio_schedule set
       day_of_week = case when $2::boolean then $3::smallint else day_of_week end,
       air_date = case when $2::boolean then $4::date else air_date end,
       start_time = coalesce($5::time, start_time),
       duration_minutes = coalesce($6::integer, duration_minutes)
     where id = $1`,
    [id, moveDay, input.dayOfWeek ?? null, input.airDate ?? null, input.startTime ?? null, input.durationMinutes ?? null],
  );
  if (!rowCount) return null;
  const { rows } = await pool.query<RadioScheduleEntry>(`${SELECT} where s.id = $1`, [id]);
  return rows[0] ?? null;
}
