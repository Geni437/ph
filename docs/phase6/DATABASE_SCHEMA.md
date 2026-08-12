# Phase 6 — Database Schema (Ministries)

Three new tables, one new security-definer helper function, and two new additive policies on Phase 1's `profiles` table. No other phase's schema changes.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real request/approve/remove round-trips, including a live RLS-isolation check against a second and third real account — see `TEST_REPORT.md`.

## `ministry_categories`

```sql
create table public.ministry_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```

## `ministries`

```sql
create table public.ministries (
  id                uuid primary key default gen_random_uuid(),
  name              text not null check (char_length(trim(name)) between 1 and 120),
  description       text,
  meeting_schedule  text,
  location          text,
  image_url         text,
  category_id       uuid references public.ministry_categories (id),
  leader_id         uuid references public.profiles (id),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
```
`leader_id` is the sole source of per-resource leadership this phase — see `ARCHITECTURE_SUMMARY.md`.

## `ministry_members`

```sql
create table public.ministry_members (
  id            uuid primary key default gen_random_uuid(),
  ministry_id   uuid not null references public.ministries (id) on delete cascade,
  user_id       uuid not null references public.profiles (id) on delete cascade,
  status        text not null default 'pending' check (status in ('pending', 'approved', 'declined')),
  requested_at  timestamptz not null default now(),
  decided_at    timestamptz,
  decided_by    uuid references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (ministry_id, user_id)
);
```
One row per `(ministry, user)`. Re-requesting after a decline upserts the same row back to `pending` rather than inserting a duplicate. Leaving or being removed **deletes the row outright** — confirmed live: after a leader removed an approved member, `select count(*) from ministry_members where ministry_id = ...` dropped from 1 to 0, not a status change.

## Triggers

```sql
create trigger trg_ministry_categories_set_updated_at before update on public.ministry_categories for each row execute function public.set_updated_at();
create trigger trg_ministries_set_updated_at before update on public.ministries for each row execute function public.set_updated_at();
create trigger trg_ministry_members_set_updated_at before update on public.ministry_members for each row execute function public.set_updated_at();
```
Reuses Phase 1's `set_updated_at()` helper.

## Security-definer helper

```sql
create or replace function public.is_ministry_leader(ministry_id uuid, uid uuid)
returns boolean language sql security definer stable as $$
  select exists (
    select 1 from public.ministries m where m.id = ministry_id and m.leader_id = uid
  );
$$;
```
Same pattern as Phase 1's `is_admin(uid)` — avoids RLS self-recursion by running with definer privileges rather than re-triggering RLS on `ministries` from inside a `ministry_members` policy.

## RLS — `ministry_categories` / `ministries`

```sql
alter table public.ministry_categories enable row level security;
create policy "ministry_categories_select_authenticated" on public.ministry_categories
  for select to authenticated using (true);
create policy "ministry_categories_admin_all" on public.ministry_categories
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.ministries enable row level security;
create policy "ministries_select_authenticated" on public.ministries
  for select to authenticated using (true);
create policy "ministries_admin_all" on public.ministries
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
Same authenticated-read/admin-write shape as `event_categories`/`events`. Leaders don't edit ministry metadata itself this phase — that stays admin-managed.

## RLS — `ministry_members`

```sql
alter table public.ministry_members enable row level security;

create policy "ministry_members_self_select" on public.ministry_members
  for select to authenticated using (auth.uid() = user_id);

create policy "ministry_members_self_insert" on public.ministry_members
  for insert to authenticated
  with check (auth.uid() = user_id and status = 'pending');
create policy "ministry_members_self_update" on public.ministry_members
  for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id and status = 'pending');

create policy "ministry_members_self_delete" on public.ministry_members
  for delete to authenticated using (auth.uid() = user_id);

create policy "ministry_members_leader_select" on public.ministry_members
  for select to authenticated using (public.is_ministry_leader(ministry_id, auth.uid()));
create policy "ministry_members_leader_update" on public.ministry_members
  for update to authenticated
  using (public.is_ministry_leader(ministry_id, auth.uid()))
  with check (public.is_ministry_leader(ministry_id, auth.uid()));
create policy "ministry_members_leader_delete" on public.ministry_members
  for delete to authenticated using (public.is_ministry_leader(ministry_id, auth.uid()));

create policy "ministry_members_admin_all" on public.ministry_members
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));
```
The `self_insert`/`self_update` `with check (... and status = 'pending')` clauses mean a member's own write can only ever land on `pending` — verified live: a non-leader's direct `PATCH` attempting to set another user's row to `declined` affected **zero rows**, not an error, which is exactly how Postgres RLS is supposed to fail a write silently rather than leaking existence via an error message.

## New additive `profiles` policies

```sql
create policy "profiles_select_by_ministry_leader" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.ministry_members mm
    join public.ministries m on m.id = mm.ministry_id
    where mm.user_id = profiles.id and m.leader_id = auth.uid()
  ));

create policy "profiles_select_ministry_leaders" on public.profiles
  for select to authenticated
  using (exists (
    select 1 from public.ministries m where m.leader_id = profiles.id
  ));
```
Both are `select`-only and additive — Postgres RLS policies are OR'd together, so these only *broaden* who else's row is visible for two specific relationships, never narrowing Phase 1's existing own-row/admin policies. Confirmed live: the leader's own PostgREST query for `ministry_members` joined with `profiles!user_id(display_name)` returned the requester's real display name, not `null`.

## Sample data inserted this phase

Four `ministry_categories` rows (Youth, Worship, Outreach, Community) and one `ministries` row ("Worship Team"), with `leader_id` pointing at the existing seeded "Phase4 Debug" test account. **This is placeholder content**, not the client's real ministries list — see `KNOWN_ISSUES.md`.
