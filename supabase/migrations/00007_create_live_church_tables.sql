-- Live Church: sermons/podcasts/live-streaming. Extends the lightweight
-- `sermons` table Phase 2 created, rather than replacing it, exactly as
-- that migration's comment anticipated.

create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.sermons
  add column description text,
  add column video_url text,        -- YouTube video ID, for on-demand watching
  add column audio_url text,        -- direct-playable audio file URL ("podcast" mode + downloads)
  add column duration_seconds integer,
  add column category_id uuid references public.categories (id);

alter table public.live_stream_status
  add column youtube_video_id text;

create table public.sermon_bookmarks (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles (id) on delete cascade,
  sermon_id   uuid not null references public.sermons (id) on delete cascade,
  created_at  timestamptz not null default now(),
  unique (user_id, sermon_id)
);

-- One row per user per sermon, regardless of whether they were watching
-- video or listening to audio — a deliberate simplification rather than
-- tracking per-media-type progress.
create table public.sermon_playback_progress (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references public.profiles (id) on delete cascade,
  sermon_id         uuid not null references public.sermons (id) on delete cascade,
  position_seconds  integer not null default 0,
  duration_seconds  integer,
  updated_at        timestamptz not null default now(),
  unique (user_id, sermon_id)
);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_categories_set_updated_at before update on public.categories for each row execute function public.set_updated_at();
create trigger trg_sermon_playback_progress_set_updated_at before update on public.sermon_playback_progress for each row execute function public.set_updated_at();
