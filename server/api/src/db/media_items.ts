import { pool } from './pool.js';

export interface MediaItem {
  id: string;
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
  created_at: string;
  updated_at: string;
  published_at: string | null;
}

export async function createMediaItem(input: {
  title: string;
  description?: string;
  category?: string;
  contentType?: string;
}): Promise<MediaItem> {
  const { rows } = await pool.query<MediaItem>(
    `insert into media_items (title, description, category, content_type, status)
     values ($1, $2, $3, $4, 'processing')
     returning *`,
    [input.title, input.description ?? null, input.category ?? null, input.contentType ?? 'sermon'],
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
    `select * from media_items order by created_at desc limit 200`,
  );
  return rows;
}

export async function getMediaItem(id: string): Promise<MediaItem | null> {
  const { rows } = await pool.query<MediaItem>(`select * from media_items where id = $1`, [id]);
  return rows[0] ?? null;
}
