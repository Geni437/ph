-- event_categories: same authenticated-read / admin-write shape as every
-- other Church Hub / Live Church content table.
alter table public.event_categories enable row level security;

create policy "event_categories_select_authenticated" on public.event_categories
  for select to authenticated using (true);

create policy "event_categories_admin_all" on public.event_categories
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- event_rsvps: a direct member action with no external service involved
-- (unlike Giving's tables) — owner-all, same shape as sermon_bookmarks.
alter table public.event_rsvps enable row level security;

create policy "event_rsvps_owner_all" on public.event_rsvps
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- No new policy needed for `events` — Phase 2's existing
-- _select_authenticated/_admin_all policies already cover the new columns
-- added in 00011.
