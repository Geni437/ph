-- Security-definer helper, same pattern as is_admin(uid) from Phase 1 —
-- lets a leader-scoped policy be checked without RLS self-recursion.
create or replace function public.is_ministry_leader(ministry_id uuid, uid uuid)
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.ministries m where m.id = ministry_id and m.leader_id = uid
  );
$$;

-- ministry_categories / ministries: authenticated-read, admin-write —
-- same shape as event_categories/events. Leaders don't edit ministry
-- metadata itself this phase (name/description/schedule) — admin-managed.
alter table public.ministry_categories enable row level security;

create policy "ministry_categories_select_authenticated" on public.ministry_categories
  for select to authenticated using (true);

create policy "ministry_categories_admin_all" on public.ministry_categories
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

alter table public.ministries enable row level security;

create policy "ministries_select_authenticated" on public.ministries
  for select to authenticated using (true);

create policy "ministries_admin_all" on public.ministries
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- ministry_members: three actors, each scoped tightly.
alter table public.ministry_members enable row level security;

-- A member sees their own request/membership row.
create policy "ministry_members_self_select" on public.ministry_members
  for select to authenticated
  using (auth.uid() = user_id);

-- A member may request to join, and may re-request after a decline —
-- but the check clause means a self-write can only ever land on
-- 'pending', never 'approved'/'declined' (only a leader/admin can set those).
create policy "ministry_members_self_insert" on public.ministry_members
  for insert to authenticated
  with check (auth.uid() = user_id and status = 'pending');

create policy "ministry_members_self_update" on public.ministry_members
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id and status = 'pending');

-- A member may leave (delete their own row outright — leaving isn't a
-- status, it's just no longer having a row).
create policy "ministry_members_self_delete" on public.ministry_members
  for delete to authenticated
  using (auth.uid() = user_id);

-- A ministry's leader sees and decides on requests/members for their own
-- ministry only (never another ministry's), and may remove a member.
create policy "ministry_members_leader_select" on public.ministry_members
  for select to authenticated
  using (public.is_ministry_leader(ministry_id, auth.uid()));

create policy "ministry_members_leader_update" on public.ministry_members
  for update to authenticated
  using (public.is_ministry_leader(ministry_id, auth.uid()))
  with check (public.is_ministry_leader(ministry_id, auth.uid()));

create policy "ministry_members_leader_delete" on public.ministry_members
  for delete to authenticated
  using (public.is_ministry_leader(ministry_id, auth.uid()));

create policy "ministry_members_admin_all" on public.ministry_members
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));

-- New, narrowly-scoped `profiles` policies — the one cross-cutting
-- change to an earlier phase's table this phase needs. Additive
-- select-only grants (RLS policies are OR'd together); they don't touch
-- or narrow Phase 1's own-row/admin policies, they only broaden *who
-- else's* row is visible, for exactly two relationships:

-- A leader must be able to read the display name of someone who
-- requested/joined their ministry.
create policy "profiles_select_by_ministry_leader" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.ministry_members mm
    join public.ministries m on m.id = mm.ministry_id
    where mm.user_id = profiles.id and m.leader_id = auth.uid()
  ));

-- Any browsing member must be able to see a ministry's leader's name.
create policy "profiles_select_ministry_leaders" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.ministries m where m.leader_id = profiles.id
  ));
