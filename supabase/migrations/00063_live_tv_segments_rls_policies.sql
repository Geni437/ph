-- live_tv_segments: same authenticated-read / admin-write shape as
-- live_stream_status and every other Church Hub content table.
alter table public.live_tv_segments enable row level security;

create policy "live_tv_segments_select_authenticated" on public.live_tv_segments
  for select to authenticated using (true);

create policy "live_tv_segments_admin_all" on public.live_tv_segments
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
