# Phase 5 — Database Schema (Events)

Builds on Phase 2's `events` table via `ALTER TABLE`, plus two new tables. No changes to any other phase's schema.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) and verified with real RSVP round-trips, including an upsert-not-duplicate confirmation — see `TEST_REPORT.md`.

## `events` — extended

```sql
alter table public.events
  add column description text,
  add column category_id uuid references public.event_categories (id);
```
Columns before this phase: `id, title, starts_at, ends_at, location, image_url, created_at, updated_at` (Phase 2). `description` backs the detail screen's body text; `category_id` is nullable — an event without a category is valid, it just won't appear under any category filter.

## `event_categories`

```sql
create table public.event_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```
Deliberately distinct from `live_church`'s `categories` table — see `ARCHITECTURE_SUMMARY.md` for why.

## `event_rsvps`

```sql
create table public.event_rsvps (
  id           uuid primary key default gen_random_uuid(),
  event_id     uuid not null references public.events (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  status       text not null check (status in ('going', 'not_going')),
  guest_count  integer not null default 0 check (guest_count >= 0),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (event_id, user_id)
);
```
One row per user per event, upserted on `(event_id, user_id)`. Changing your mind updates the row — confirmed live: switching one seeded event's RSVP from `going` to `not_going` updated that row's `status` and `updated_at` in place, with the table's total row count unchanged.

## Triggers

```sql
create trigger trg_event_categories_set_updated_at before update on public.event_categories for each row execute function public.set_updated_at();
create trigger trg_event_rsvps_set_updated_at before update on public.event_rsvps for each row execute function public.set_updated_at();
```
Reuses Phase 1's `set_updated_at()` helper.

## RLS

```sql
alter table public.event_categories enable row level security;
create policy "event_categories_select_authenticated" on public.event_categories
  for select to authenticated using (true);
create policy "event_categories_admin_all" on public.event_categories
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.event_rsvps enable row level security;
create policy "event_rsvps_owner_all" on public.event_rsvps
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
```
`event_rsvps` gets owner-**all** (not owner-read-only, unlike Giving's `gifts`/`recurring_gifts`) — an RSVP is written directly by the client with no external service standing between the request and the row, so there's a real client-side write path for RLS to authorize. No new policy needed for `events` itself — Phase 2's existing `_select_authenticated`/`_admin_all` policies already cover the new columns.

## Sample data inserted this phase

Four `event_categories` rows (General, Youth, Outreach, Worship Night) and updates to both existing seeded `events` rows (adding a description and category to "Community Potluck," and inserting a second event, "Youth Night: Game On," with its own category). **These are placeholder categories/content**, not the client's real event/category list — see `KNOWN_ISSUES.md`.
