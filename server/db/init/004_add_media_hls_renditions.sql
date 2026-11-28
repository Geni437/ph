-- Uploaded videos are re-encoded into a low-bitrate adaptive HLS ladder
-- (server/api/src/transcode.ts): the church uplink carries ~0.65 Mbit/s, far
-- below a typical camera file. hls_path is the master playlist, relative to
-- MEDIA_STORAGE_DIR like file_path. transcode_status is null until queued.
alter table media_items add column if not exists hls_path text;
alter table media_items add column if not exists transcode_status text
  check (transcode_status in ('pending', 'processing', 'ready', 'failed', 'skipped'));
