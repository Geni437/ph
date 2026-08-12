# Phase 2 — Database Schema (Church Hub)

Builds on Phase 1's schema (`profiles`, `is_admin()`, `set_updated_at()`, `handle_new_user()`) without modifying it. Seven new tables, all sharing the same two-policy RLS shape: any authenticated member can read, only admins can write.

**This schema has been applied to a live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) as part of this phase's verification — see `TEST_REPORT.md`.

## `daily_content` — verse + declaration

```sql
create type public.daily_content_kind as enum ('verse', 'declaration');

create table public.daily_content (
  id            uuid primary key default gen_random_uuid(),
  kind          public.daily_content_kind not null,
  content_date  date not null,
  body          text not null check (char_length(trim(body)) > 0),
  reference     text,                     -- e.g. "John 3:16"; null for declarations
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (kind, content_date)
);
```
One row per kind per day. The app queries by `kind` + today's date; if no row exists for today, the card renders nothing (not an error state).

## `announcements`

```sql
create table public.announcements (
  id            uuid primary key default gen_random_uuid(),
  title         text not null check (char_length(trim(title)) between 1 and 120),
  body          text not null,
  image_url     text,
  is_pinned     boolean not null default false,
  published_at  timestamptz not null default now(),
  expires_at    timestamptz,
  created_by    uuid references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
```
The app queries pinned-first, then by `published_at` descending, filtering out any row whose `expires_at` has passed.

## `service_times`

```sql
create table public.service_times (
  id          uuid primary key default gen_random_uuid(),
  label       text not null,
  day_of_week smallint not null check (day_of_week between 0 and 6),  -- 0 = Sunday
  start_time  time not null,
  location    text,
  sort_order  integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```

## `prayer_focus`

```sql
create table public.prayer_focus (
  id          uuid primary key default gen_random_uuid(),
  week_start  date not null unique,
  title       text not null,
  body        text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```
The app queries the most recent row whose `week_start` is on or before today.

## `live_stream_status`

```sql
create table public.live_stream_status (
  id            uuid primary key default gen_random_uuid(),
  is_live       boolean not null default false,
  title         text,
  thumbnail_url text,
  updated_at    timestamptz not null default now()
);
insert into public.live_stream_status (is_live) values (false);  -- seed the one row
```
Not a true singleton table (no constraint enforcing exactly one row) — the app just queries the most-recently-updated row via `order by updated_at desc limit 1`. An admin toggles `is_live` on the existing row (or inserts a new one) when a stream starts/ends.

## `events` / `sermons` — lightweight previews

```sql
create table public.events (
  id          uuid primary key default gen_random_uuid(),
  title       text not null check (char_length(trim(title)) between 1 and 120),
  starts_at   timestamptz not null,
  ends_at     timestamptz,
  location    text,
  image_url   text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.sermons (
  id            uuid primary key default gen_random_uuid(),
  title         text not null check (char_length(trim(title)) between 1 and 160),
  speaker       text,
  series        text,
  thumbnail_url text,
  is_featured   boolean not null default false,
  published_at  timestamptz not null default now(),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
```
Deliberately minimal — Phase 5 (Events) and Phase 3 (Live Church/sermons) will `ALTER TABLE` to add whatever columns their full features need (RSVP/QR check-in fields for events; video URLs, transcripts, categories for sermons). This phase only needs enough to show a dashboard preview card.

## RLS (identical shape on all seven tables)

```sql
alter table public.<table> enable row level security;

create policy "<table>_select_authenticated" on public.<table>
  for select to authenticated using (true);

create policy "<table>_admin_all" on public.<table>
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
```
Reuses the `is_admin()` helper Phase 1 defined (as `security definer`, avoiding RLS self-recursion). No content in this schema is per-user-scoped — every authenticated member sees the same dashboard content.

## Sample/test data inserted during verification

To visually confirm every card rendered real data, 8 sample rows were inserted directly via the REST API during this session (one verse, one declaration, one announcement, two service times, one prayer focus, one event, one featured sermon). **These are clearly placeholder rows, not real church content** — see `KNOWN_ISSUES.md` for what to do about them before real use.
