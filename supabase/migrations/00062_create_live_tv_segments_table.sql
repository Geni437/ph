-- A history of Live TV broadcasts ("segments") — the admin starts one
-- (it goes live), then ends it (it archives, keeping its link/thumbnail
-- so members can replay it later). Previously `live_stream_status` was
-- a singleton with no history: turning a stream off just overwrote it
-- with nothing. This table is the source of truth going forward;
-- `live_stream_status` itself is kept in sync automatically by the
-- client (see `LiveTvSegmentRepositoryImpl`) purely so the existing
-- home-dashboard "LIVE NOW" banner keeps working unmodified.
create table public.live_tv_segments (
  id                uuid primary key default gen_random_uuid(),
  title             text,
  thumbnail_url     text,
  youtube_video_id  text,
  stream_url        text,
  is_live           boolean not null default false,
  started_at        timestamptz,
  ended_at          timestamptz,
  created_at        timestamptz not null default now()
);

-- The feed's own sort: live segment(s) first, then archived ones
-- newest-first — matches "the live one gets on top, then the others
-- follow" exactly, computed with a single ORDER BY rather than two
-- separate queries stitched together client-side.
create index live_tv_segments_feed_order_idx
  on public.live_tv_segments (is_live desc, coalesce(ended_at, started_at, created_at) desc);
