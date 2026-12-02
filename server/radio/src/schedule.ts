import { join } from 'node:path';
import pg from 'pg';
import { config } from './config.js';

export const pool = new pg.Pool({ connectionString: config.databaseUrl });

export interface Track {
  mediaItemId: string;
  title: string;
  absolutePath: string;
  durationSeconds: number | null;
}

/** One concrete airing of a schedule entry. `track` is null for a live slot. */
export interface Occurrence {
  entryId: string;
  title: string;
  startsAt: Date;
  isLive: boolean;
  /** A live slot's expected length; recordings use the file's length. */
  durationMinutes: number | null;
  track: Track | null;
}

interface OccurrenceRow {
  entry_id: string;
  title: string;
  starts_at: Date;
  is_live: boolean;
  duration_minutes: number | null;
  media_item_id: string | null;
  media_title: string | null;
  file_path: string | null;
  duration_seconds: number | null;
}

/** Every airing from yesterday through a week ahead. Postgres turns local
 * wall-clock start times into instants, so daylight saving is handled there. */
export async function loadOccurrences(now: Date): Promise<Occurrence[]> {
  const { rows } = await pool.query<OccurrenceRow>(
    `with tz as (select coalesce($2::text, current_setting('TimeZone')) as name),
     days as (
       select d::date as day
       from tz, generate_series(($1::timestamptz at time zone tz.name)::date - 1,
                                ($1::timestamptz at time zone tz.name)::date + 7,
                                interval '1 day') d
     )
     select s.id as entry_id, s.title, s.is_live, s.duration_minutes,
            m.id as media_item_id, m.title as media_title, m.file_path, m.duration_seconds,
            (days.day + s.start_time) at time zone tz.name as starts_at
     from radio_schedule s
     left join media_items m on m.id = s.media_item_id
     cross join tz
     join days on s.air_date = days.day
               or (s.air_date is null and s.day_of_week = extract(dow from days.day))
     where s.is_live or (m.status = 'ready' and m.file_path is not null)
     order by starts_at`,
    [now.toISOString(), config.timezone],
  );
  return rows.map((row) => ({
    entryId: row.entry_id,
    title: row.title,
    startsAt: row.starts_at,
    isLive: row.is_live,
    durationMinutes: row.duration_minutes,
    track: row.media_item_id && row.file_path
      ? {
          mediaItemId: row.media_item_id,
          title: row.media_title ?? row.title,
          absolutePath: join(config.mediaStorageDir, row.file_path),
          durationSeconds: row.duration_seconds,
        }
      : null,
  }));
}

export async function loadRotation(): Promise<Track[]> {
  const { rows } = await pool.query<{ id: string; title: string; file_path: string; duration_seconds: number | null }>(
    `select id, title, file_path, duration_seconds from media_items
     where content_type = 'radio_track' and status = 'ready' and file_path is not null
     order by created_at asc`,
  );
  return rows.map((row) => ({
    mediaItemId: row.id,
    title: row.title,
    absolutePath: join(config.mediaStorageDir, row.file_path),
    durationSeconds: row.duration_seconds,
  }));
}

export async function followStudio(): Promise<boolean> {
  const { rows } = await pool.query<{ follow_studio: boolean }>(`select follow_studio from radio_settings where id = 1`);
  return rows[0]?.follow_studio ?? false;
}

export type NowKind = 'live' | 'studio' | 'scheduled' | 'rotation' | 'off';

/** What the apps show as "on air now" (GET /api/radio/now reads it). Written on
 * every change and refreshed every minute, so a stopped station shows as off. */
export async function saveNow(now: {
  kind: NowKind;
  title: string;
  mediaItemId?: string | null;
  scheduleId?: string | null;
  startedAt: Date;
}): Promise<void> {
  await pool.query(
    `update radio_now set kind = $1, title = $2, media_item_id = $3, schedule_id = $4,
            started_at = $5, updated_at = now() where id = 1`,
    [now.kind, now.title, now.mediaItemId ?? null, now.scheduleId ?? null, now.startedAt.toISOString()],
  );
}

export async function touchNow(): Promise<void> {
  await pool.query(`update radio_now set updated_at = now() where id = 1`);
}

export async function saveDuration(mediaItemId: string, seconds: number): Promise<void> {
  await pool.query(
    `update media_items set duration_seconds = $2, updated_at = now() where id = $1 and duration_seconds is null`,
    [mediaItemId, Math.round(seconds)],
  );
}
