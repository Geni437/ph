import { pool } from './pool.js';

export interface TvScheduleEntry {
  id: string;
  media_item_id: string;
  day_of_week: number | null;
  air_date: string | null;
  start_time: string;
  created_at: string;
  title: string;
  duration_seconds: number | null;
}

const SELECT = `
  select s.id, s.media_item_id, s.day_of_week, to_char(s.air_date, 'YYYY-MM-DD') as air_date,
         to_char(s.start_time, 'HH24:MI:SS') as start_time, s.created_at, m.title, m.duration_seconds
  from tv_schedule s join media_items m on m.id = s.media_item_id`;

export async function listTvSchedule(): Promise<TvScheduleEntry[]> {
  const { rows } = await pool.query<TvScheduleEntry>(
    `${SELECT} order by s.air_date nulls first, s.day_of_week, s.start_time`,
  );
  return rows;
}

export async function createTvScheduleEntry(input: {
  mediaItemId: string;
  dayOfWeek: number | null;
  airDate: string | null;
  startTime: string;
}): Promise<TvScheduleEntry> {
  const { rows } = await pool.query<{ id: string }>(
    `insert into tv_schedule (media_item_id, day_of_week, air_date, start_time)
     values ($1, $2, $3, $4) returning id`,
    [input.mediaItemId, input.dayOfWeek, input.airDate, input.startTime],
  );
  const created = await pool.query<TvScheduleEntry>(`${SELECT} where s.id = $1`, [rows[0].id]);
  return created.rows[0];
}

export async function deleteTvScheduleEntry(id: string): Promise<boolean> {
  const { rowCount } = await pool.query(`delete from tv_schedule where id = $1`, [id]);
  return (rowCount ?? 0) > 0;
}
