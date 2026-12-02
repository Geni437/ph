import { join } from 'node:path';
import pg from 'pg';
import { config } from './config.js';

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

export async function loadFiller(): Promise<Programme[]> {
  const { rows } = await pool.query<ProgrammeRow>(
    `select id as media_item_id, title, file_path, duration_seconds from media_items
     where content_type = 'tv_filler' and status = 'ready' and file_path is not null
     order by sort_order asc nulls last, created_at asc`,
  );
  return rows.map(toProgramme);
}

/** Uploads don't record a duration, so the first time a file is needed its
 * probed length is written back; the admin schedule view can then show it. */
export async function saveDuration(mediaItemId: string, seconds: number): Promise<void> {
  await pool.query(
    `update media_items set duration_seconds = $2, updated_at = now() where id = $1 and duration_seconds is null`,
    [mediaItemId, Math.round(seconds)],
  );
}
