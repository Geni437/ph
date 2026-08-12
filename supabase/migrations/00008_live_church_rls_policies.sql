-- categories: same authenticated-read / admin-write shape as every other
-- Church Hub content table.
alter table public.categories enable row level security;

create policy "categories_select_authenticated" on public.categories
  for select to authenticated using (true);

create policy "categories_admin_all" on public.categories
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- sermon_bookmarks / sermon_playback_progress: personal data, owner-only.
-- No admin override needed — these aren't content an admin curates.
alter table public.sermon_bookmarks enable row level security;

create policy "sermon_bookmarks_owner_all" on public.sermon_bookmarks
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

alter table public.sermon_playback_progress enable row level security;

create policy "sermon_playback_progress_owner_all" on public.sermon_playback_progress
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- No new policies needed for `sermons`/`live_stream_status` — Phase 2's
-- existing _select_authenticated/_admin_all policies already cover the
-- new columns added in 00007.
