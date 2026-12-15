import { join } from 'node:path';
import pg from 'pg';
import { config } from './config.js';
import type { Busy, PlaylistItem } from './plan.js';

export const pool = new pg.Pool({ connectionString: config.databaseUrl });

export interface Programme {
  mediaItemId: string;
  title: string;
  absolutePath: string;
  durationSeconds: number | null;
}

export interface Occurrence extends Programme {
  entryId: string;
  startsAt: Date;
}

interface ProgrammeRow {
  media_item_id: string;
  title: string;
  file_path: string;
  duration_seconds: number | null;
}

function toProgramme(row: ProgrammeRow): Programme {
  return {
    mediaItemId: row.media_item_id,
    title: row.title,
    absolutePath: join(config.mediaStorageDir, row.file_path),
    durationSeconds: row.duration_seconds,
  };
}

/** Every concrete airing from yesterday (a programme may run past midnight)
 * through a week ahead. Postgres turns local wall-clock start times into
 * instants, so daylight-saving changes are handled there. */
export async function loadOccurrences(now: Date): Promise<Occurrence[]> {
  const { rows } = await pool.query<ProgrammeRow & { entry_id: string; starts_at: Date }>(
    `with tz as (select coalesce($2::text, current_setting('TimeZone')) as name),
     days as (
       select d::date as day
       from tz, generate_series(($1::timestamptz at time zone tz.name)::date - 1,
                                ($1::timestamptz at time zone tz.name)::date + 7,
                                interval '1 day') d
     )
     select s.id as entry_id, m.id as media_item_id, m.title, m.file_path, m.duration_seconds,
            (days.day + s.start_time) at time zone tz.name as starts_at
     from tv_schedule s
     join media_items m on m.id = s.media_item_id
     cross join tz
     join days on s.air_date = days.day
               or (s.air_date is null and s.day_of_week = extract(dow from days.day))
     where m.status = 'ready' and m.file_path is not null
     order by starts_at`,
    [now.toISOString(), config.timezone],
  );
  return rows.map((row) => ({ ...toProgramme(row), entryId: row.entry_id, startsAt: row.starts_at }));
}

/** The TV videos that fill the free time, in playlist order: sections in
 * their order, then videos not in a section yet; within each, the video's own
 * order (unset last, oldest first). Videos set to a fixed time play only where
 * they're placed on the timeline, so they stay out. Videos whose length isn't
 * known yet are left out until it is. */
export async function loadPlaylist(): Promise<(PlaylistItem & { absolutePath: string })[]> {
  const { rows } = await pool.query<ProgrammeRow & { section_id: string | null; section_name: string | null }>(
    `select m.id as media_item_id, m.title, m.file_path, m.duration_seconds,
            s.id as section_id, s.name as section_name
     from media_items m
     left join tv_sections s on s.id = m.section_id
     where m.content_type in ('tv_filler', 'other') and not m.tv_fixed and m.status = 'ready' and m.file_path is not null
       and m.duration_seconds > 0
     order by s.sort_order asc nulls last, m.sort_order asc nulls last, m.created_at asc`,
  );
  return rows.map((row) => ({
    ...toProgramme(row),
    durationSeconds: row.duration_seconds ?? 0,
    sectionId: row.section_id,
    sectionName: row.section_name,
  }));
}

/** A programme whose length isn't known yet is taken to run this long. */
const UNKNOWN_LENGTH_S = 30 * 60;

/**
 * The playlist's week around [at]: it starts at the top every Sunday 00:00 in
 * the channel's time zone. [busy] covers the scheduled programmes from the day
 * before that Sunday to 8 days after it, each running its length or until the
 * next one starts.
 */
export async function loadWeekWindow(at: Date): Promise<{ weekStartMs: number; weekEndMs: number; busy: Busy[] }> {
  const { rows } = await pool.query<{ week_start: Date; week_end: Date; starts_at: Date; duration_seconds: number | null }>(
    `with tz as (select coalesce($2::text, current_setting('TimeZone')) as name),
     week as (
       select (($1::timestamptz at time zone tz.name)::date
               - extract(dow from ($1::timestamptz at time zone tz.name))::int) as sunday
       from tz
     ),
     days as (
       select d::date as day from week, generate_series(week.sunday - 1, week.sunday + 8, interval '1 day') d
     )
     select (week.sunday::timestamp at time zone tz.name) as week_start,
            ((week.sunday + 7)::timestamp at time zone tz.name) as week_end,
            (days.day + s.start_time) at time zone tz.name as starts_at,
            m.duration_seconds
     from week cross join tz
     left join (tv_schedule s
                join media_items m on m.id = s.media_item_id and m.status = 'ready' and m.file_path is not null
                join days on s.air_date = days.day
                          or (s.air_date is null and s.day_of_week = extract(dow from days.day)))
       on true
     order by starts_at nulls first`,
    [at.toISOString(), config.timezone],
  );
  const weekStartMs = new Date(rows[0].week_start).getTime();
  const weekEndMs = new Date(rows[0].week_end).getTime();
  const starts = rows.filter((r) => r.starts_at !== null);
  const busy = starts.map((r, i) => {
    const startMs = new Date(r.starts_at).getTime();
    const ownEnd = startMs + (r.duration_seconds ?? UNKNOWN_LENGTH_S) * 1000;
    const next = starts[i + 1];
    return { startMs, endMs: next ? Math.min(ownEnd, new Date(next.starts_at).getTime()) : ownEnd };
  });
  return { weekStartMs, weekEndMs, busy };
}

/** The local day [00:00, next 00:00) of a YYYY-MM-DD date, as instants. */
export async function dayBounds(day: string): Promise<{ fromMs: number; toMs: number }> {
  const { rows: [r] } = await pool.query<{ s: Date; e: Date }>(
    `with tz as (select coalesce($2::text, current_setting('TimeZone')) as name)
     select ($1::date)::timestamp at time zone tz.name as s, ($1::date + 1)::timestamp at time zone tz.name as e from tz`,
    [day, config.timezone],
  );
  return { fromMs: new Date(r.s).getTime(), toMs: new Date(r.e).getTime() };
}

/** Uploads don't record a duration, so the first time a file is needed its
 * probed length is written back; the admin schedule view can then show it. */
export async function saveDuration(mediaItemId: string, seconds: number): Promise<void> {
  await pool.query(
    `update media_items set duration_seconds = $2, updated_at = now() where id = $1 and duration_seconds is null`,
    [mediaItemId, Math.round(seconds)],
  );
}
