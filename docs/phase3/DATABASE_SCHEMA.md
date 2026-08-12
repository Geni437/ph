# Phase 3 — Database Schema (Live Church)

Builds on Phases 1–2's schema without modifying any existing table's meaning — `sermons` and `live_stream_status` (both Phase 2, lightweight-preview tables) are extended via `ALTER TABLE`, exactly as Phase 2's migration comments anticipated.

**This schema has been applied to the live project** (`bgtnvenbjrnplmsajzly`, via `supabase db push`) as part of this phase's verification — see `TEST_REPORT.md`.

## `sermons` — extended

```sql
alter table public.sermons
  add column description text,
  add column video_url text,        -- YouTube video ID for on-demand watching
  add column audio_url text,        -- direct-playable audio file URL ("podcast" mode + downloads)
  add column duration_seconds integer,
  add column category_id uuid references public.categories (id);
```
"Podcasts" is not a separate content type — it's the same `sermons` row set, filtered to `audio_url is not null`. A sermon can have both `video_url` and `audio_url`, either alone, or (in principle) neither.

## `categories`

```sql
create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
```

## `live_stream_status` — extended

```sql
alter table public.live_stream_status
  add column youtube_video_id text;
```
An admin sets `is_live = true` and `youtube_video_id` together when a stream starts. The Watch Live screen shows a calm "not live right now" state whenever `is_live` is `false` — never an error.

## `sermon_bookmarks`

```sql
create table public.sermon_bookmarks (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  sermon_id   uuid not null references public.sermons (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (user_id, sermon_id)
);
```

## `sermon_playback_progress`

```sql
create table public.sermon_playback_progress (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  sermon_id         uuid not null references public.sermons (id) on delete cascade,
  position_seconds  integer not null default 0,
  duration_seconds  integer,
  updated_at        timestamptz not null default now(),
  unique (user_id, sermon_id)
);
```
One row per user per sermon, regardless of whether they were watching video or listening to audio — a deliberate simplification over tracking per-media-type progress. Upserted via `on_conflict: 'user_id,sermon_id'`. Both the "History" tab and the "Continue Watching" row are derived, client-side views over this one table — `getPlaybackHistory` is the only read query.

## Triggers

```sql
create trigger trg_categories_set_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

create trigger trg_sermon_playback_progress_set_updated_at
  before update on public.sermon_playback_progress
  for each row execute function public.set_updated_at();
```
Reuses Phase 1's `set_updated_at()` helper.

## RLS

```sql
-- categories: same authenticated-read / admin-write shape as every Phase 2 table
alter table public.categories enable row level security;
create policy "categories_select_authenticated" on public.categories
  for select to authenticated using (true);
create policy "categories_admin_all" on public.categories
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- sermon_bookmarks / sermon_playback_progress: owner-only, single policy each
alter table public.sermon_bookmarks enable row level security;
create policy "sermon_bookmarks_owner_all" on public.sermon_bookmarks
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

alter table public.sermon_playback_progress enable row level security;
create policy "sermon_playback_progress_owner_all" on public.sermon_playback_progress
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
```
No new policies were needed for `sermons`/`live_stream_status` — Phase 2's existing `_select_authenticated`/`_admin_all` policies already cover the new columns, since RLS is row-scoped, not column-scoped.

## Sample data updated during verification

The one sermon row seeded in Phase 2 ("Walking in Faith") was updated via the Supabase Management API's SQL endpoint (using the already-linked personal access token, not the service_role key) to add a real YouTube `video_url`, a real streamable `audio_url`, a `duration_seconds`, a `description`, and a link to one newly-inserted `categories` row ("Sunday Service") — specifically so this phase's video/audio playback, bookmarking, and downloading were exercised against real, playable media. See `KNOWN_ISSUES.md`.
