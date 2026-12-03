import { pool } from './pool.js';

export interface MediaItem {
  id: string;
  sort_order: number | null;
  title: string;
  description: string | null;
  category: string | null;
  content_type: string;
  status: string;
  file_path: string | null;
  file_size_bytes: string | null;
  mime_type: string | null;
  duration_seconds: number | null;
  thumbnail_path: string | null;
  hls_path: string | null;
  transcode_status: 'pending' | 'processing' | 'ready' | 'failed' | 'skipped' | null;
  /** The radio cleans up the voice when it plays this item (never for music). */
  speech_cleanup: boolean;
  created_at: string;
  updated_at: string;
  published_at: string | null;
}

/** Spoken content: cleaned up on air unless the admin turns it off. */
const SPEECH_BY_DEFAULT = ['sermon', 'message'];

export async function createMediaItem(input: {
  title: string;
  description?: string;
  category?: string;
  contentType?: string;
  speechCleanup?: boolean;
}): Promise<MediaItem> {
  const contentType = input.contentType ?? 'sermon';
  const speechCleanup = input.speechCleanup ?? SPEECH_BY_DEFAULT.includes(contentType);
  const { rows } = await pool.query<MediaItem>(
    `insert into media_items (title, description, category, content_type, status, speech_cleanup)
     values ($1, $2, $3, $4, 'processing', $5)
     returning *`,
    [input.title, input.description ?? null, input.category ?? null, contentType, speechCleanup],
  );
  return rows[0];
}

export async function markMediaItemReady(
  id: string,
  file: { filePath: string; fileSizeBytes: number; mimeType: string },
): Promise<MediaItem | null> {
  const { rows } = await pool.query<MediaItem>(
    `update media_items
     set status = 'ready', file_path = $2, file_size_bytes = $3, mime_type = $4,
         published_at = now(), updated_at = now()
     where id = $1
     returning *`,
    [id, file.filePath, file.fileSizeBytes, file.mimeType],
  );
  return rows[0] ?? null;
}

export async function listMediaItems(): Promise<MediaItem[]> {
  const { rows } = await pool.query<MediaItem>(
    `select * from media_items order by created_at desc limit 500`,
  );
  return rows;
}

export async function getMediaItem(id: string): Promise<MediaItem | null> {
  const { rows } = await pool.query<MediaItem>(`select * from media_items where id = $1`, [id]);
  return rows[0] ?? null;
}

export async function updateMediaItem(
  id: string,
  input: { title?: string; description?: string | null; contentType?: string; speechCleanup?: boolean },
): Promise<MediaItem | null> {
  const { rows } = await pool.query<MediaItem>(
    `update media_items
     set title = coalesce($2, title),
         description = case when $3::boolean then $4 else description end,
         content_type = coalesce($5, content_type),
         speech_cleanup = coalesce($6, speech_cleanup),
         updated_at = now()
     where id = $1
     returning *`,
    [id, input.title ?? null, input.description !== undefined, input.description ?? null, input.contentType ?? null, input.speechCleanup ?? null],
  );
  return rows[0] ?? null;
}

/** Where an item is used, so the admin app can warn before deleting it. */
export async function mediaItemUsage(id: string): Promise<{ tvSchedule: number; radioSchedule: number; radioQueue: number }> {
  const { rows } = await pool.query<{ tv: string; radio: string; queue: string }>(
    `select (select count(*) from tv_schedule where media_item_id = $1) as tv,
            (select count(*) from radio_schedule where media_item_id = $1) as radio,
            (select count(*) from radio_queue where media_item_id = $1) as queue`,
    [id],
  );
  return { tvSchedule: Number(rows[0].tv), radioSchedule: Number(rows[0].radio), radioQueue: Number(rows[0].queue) };
}

/** Deletes the row; schedule entries and queued plays go with it (on delete cascade). */
export async function deleteMediaItem(id: string): Promise<MediaItem | null> {
  const { rows } = await pool.query<MediaItem>(`delete from media_items where id = $1 returning *`, [id]);
  return rows[0] ?? null;
}

/** Sets the play/list order of the given items to their position in `ids`. */
export async function setMediaOrder(ids: string[]): Promise<void> {
  await pool.query(
    `update media_items m set sort_order = o.position, updated_at = now()
     from unnest($1::uuid[]) with ordinality as o(id, position)
     where m.id = o.id`,
    [ids],
  );
}
