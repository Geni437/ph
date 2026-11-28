import { join } from 'node:path';
import pg from 'pg';
import { config } from './config.js';

export interface Track {
  id: string;
  absolutePath: string;
}

/** Radio tracks reuse the Phase 1 media_items/upload pipeline (content_type
 * 'radio_track') rather than a separate upload path — see
 * db/init/002_add_radio_track_content_type.sql. */
export async function loadPlaylist(): Promise<Track[]> {
  const pool = new pg.Pool({ connectionString: config.databaseUrl });
  try {
    const { rows } = await pool.query<{ id: string; file_path: string }>(
      `select id, file_path from media_items
       where content_type = 'radio_track' and status = 'ready' and file_path is not null
       order by created_at asc`,
    );
    return rows.map((row) => ({
      id: row.id,
      absolutePath: join(config.mediaStorageDir, row.file_path),
    }));
  } finally {
    await pool.end();
  }
}
