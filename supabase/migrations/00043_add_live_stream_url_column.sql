-- Live TV can now broadcast a direct HLS stream (e.g. a real 24/7
-- Christian TV network) instead of only a YouTube video. `stream_url`
-- is deliberately a separate nullable column rather than repurposing
-- `youtube_video_id` -- the client app picks whichever is set
-- (stream_url takes priority) to decide which video player to use.
alter table public.live_stream_status add column stream_url text;
