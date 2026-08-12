alter table public.dream_tags enable row level security;
create policy "dream_tags_select_authenticated" on public.dream_tags
  for select to authenticated using (true);
create policy "dream_tags_admin_all" on public.dream_tags
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.dream_entries enable row level security;

-- Full self-service CRUD on a member's own entries — the first table
-- in this codebase where a member can update and delete their own
-- authored content, not just insert or toggle a row.
create policy "dream_entries_self_select" on public.dream_entries
  for select to authenticated using (auth.uid() = user_id);
create policy "dream_entries_self_insert" on public.dream_entries
  for insert to authenticated with check (auth.uid() = user_id);
create policy "dream_entries_self_update" on public.dream_entries
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "dream_entries_self_delete" on public.dream_entries
  for delete to authenticated using (auth.uid() = user_id);

-- Admin visibility is conditional on the member's own share toggle —
-- not a blanket admin_all. An admin sees and may reply to a shared
-- entry; an unshared entry is invisible to admins, full stop.
create policy "dream_entries_admin_select_shared" on public.dream_entries
  for select to authenticated
  using (public.is_admin(auth.uid()) and is_shared);
create policy "dream_entries_admin_reply_shared" on public.dream_entries
  for update to authenticated
  using (public.is_admin(auth.uid()) and is_shared)
  with check (public.is_admin(auth.uid()) and is_shared);
