-- Ties a live_tv_segments row back to a ph-media-server control-api session
-- id, so "End broadcast" on a self-hosted stream can actually tell the media
-- server to stop (kick the publisher, finalize the archive) rather than just
-- flipping the DB row. Null for externally-hosted broadcasts (YouTube/a
-- pasted HLS URL), which have no server-side session to stop.
alter table public.live_tv_segments
  add column media_session_id text;
