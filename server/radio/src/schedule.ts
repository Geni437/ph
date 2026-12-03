import { join } from 'node:path';
import pg from 'pg';
import { config } from './config.js';

export const pool = new pg.Pool({ connectionString: config.databaseUrl });

export interface Track {
  mediaItemId: string;
  title: string;
  absolutePath: string;
  durationSeconds: number | null;
  /** Clean up the voice as it airs (media_items.speech_cleanup). */
  speechCleanup: boolean;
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
  speech_cleanup: boolean | null;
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
            m.id as media_item_id, m.title as media_title, m.file_path, m.duration_seconds, m.speech_cleanup,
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
          speechCleanup: row.speech_cleanup === true,
        }
      : null,
  }));
}

export async function loadRotation(): Promise<Track[]> {
  const { rows } = await pool.query<{ id: string; title: string; file_path: string; duration_seconds: number | null; speech_cleanup: boolean }>(
    `select id, title, file_path, duration_seconds, speech_cleanup from media_items
     where content_type = 'radio_track' and status = 'ready' and file_path is not null
     order by sort_order asc nulls last, created_at asc`,
  );
  return rows.map((row) => ({
    mediaItemId: row.id,
    title: row.title,
    absolutePath: join(config.mediaStorageDir, row.file_path),
    durationSeconds: row.duration_seconds,
    speechCleanup: row.speech_cleanup,
  }));
}

/** The head of "play next" (queued from the studio), without removing it. */
export async function peekQueue(): Promise<(Track & { queueId: string }) | null> {
  const { rows } = await pool.query<{ queue_id: string; id: string; title: string; file_path: string; duration_seconds: number | null; speech_cleanup: boolean }>(
    `select q.id as queue_id, m.id, m.title, m.file_path, m.duration_seconds, m.speech_cleanup
     from radio_queue q join media_items m on m.id = q.media_item_id
     where m.status = 'ready' and m.file_path is not null
     order by q.position, q.created_at limit 1`,
  );
  const row = rows[0];
  if (!row) return null;
  return {
    queueId: row.queue_id,
    mediaItemId: row.id,
    title: row.title,
    absolutePath: join(config.mediaStorageDir, row.file_path),
    durationSeconds: row.duration_seconds,
    speechCleanup: row.speech_cleanup,
  };
}

export async function removeQueued(queueId: string): Promise<void> {
  await pool.query(`delete from radio_queue where id = $1`, [queueId]);
}

/** A ready file to play on the cartwall (any type; jingles are the usual). */
export async function findJingle(mediaItemId: string): Promise<Track | null> {
  if (!/^[0-9a-f-]{36}$/i.test(mediaItemId)) return null;
  const { rows } = await pool.query<{ id: string; title: string; file_path: string; duration_seconds: number | null; speech_cleanup: boolean }>(
    `select id, title, file_path, duration_seconds, speech_cleanup from media_items
     where id = $1 and status = 'ready' and file_path is not null`,
    [mediaItemId],
  );
  const row = rows[0];
  return row
    ? { mediaItemId: row.id, title: row.title, absolutePath: join(config.mediaStorageDir, row.file_path), durationSeconds: row.duration_seconds, speechCleanup: row.speech_cleanup }
    : null;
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
  nextTitle?: string | null;
}): Promise<void> {
  await pool.query(
    `update radio_now set kind = $1, title = $2, media_item_id = $3, schedule_id = $4,
            started_at = $5, next_title = $6, updated_at = now() where id = 1`,
    [now.kind, now.title, now.mediaItemId ?? null, now.scheduleId ?? null, now.startedAt.toISOString(), now.nextTitle ?? null],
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
