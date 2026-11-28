-- Direct-playable HLS URL from the self-hosted media server, parallel to
-- `live_tv_segments.stream_url`. `video_url` stays exactly what it's always
-- been (a YouTube video ID) — the player prefers `hosted_video_url` when
-- it's set, falling back to the YouTube flow unchanged otherwise, so every
-- existing sermon keeps working untouched.
alter table public.sermons
  add column hosted_video_url text;
