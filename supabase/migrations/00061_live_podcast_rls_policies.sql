-- live_podcast_sessions: same authenticated-read / admin-write shape as
-- live_stream_status — every member needs to see whether a session is
-- live/scheduled, only an admin schedules/starts/ends one.
alter table public.live_podcast_sessions enable row level security;

create policy "live_podcast_sessions_select_authenticated"
  on public.live_podcast_sessions
  for select to authenticated using (true);

create policy "live_podcast_sessions_admin_all" on public.live_podcast_sessions
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
