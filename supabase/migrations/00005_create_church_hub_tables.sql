-- Church Hub dashboard content. All authenticated-read / admin-write.
-- `events` and `sermons` are deliberately lightweight previews here — Phase 3
-- (sermons/live streaming) and Phase 5 (events) will ALTER TABLE to add the
-- columns their full features need; this phase only needs enough to show a
-- dashboard card.

create type public.daily_content_kind as enum ('verse', 'declaration');

create table public.daily_content (
  id            uuid primary key default gen_random_uuid(),
  kind          public.daily_content_kind not null,
  content_date  date not null,
  body          text not null check (char_length(trim(body)) > 0),
  reference     text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (kind, content_date)
);
comment on table public.daily_content is 'Daily verse / daily prophetic declaration shown on the Church Hub dashboard.';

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

create table public.service_times (
  id          uuid primary key default gen_random_uuid(),
  label       text not null,
  day_of_week smallint not null check (day_of_week between 0 and 6),
  start_time  time not null,
  location    text,
  sort_order  integer not null default 0,
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
comment on column public.service_times.day_of_week is '0 = Sunday, 6 = Saturday.';

create table public.prayer_focus (
  id          uuid primary key default gen_random_uuid(),
  week_start  date not null unique,
  title       text not null,
  body        text not null,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.live_stream_status (
  id            uuid primary key default gen_random_uuid(),
  is_live       boolean not null default false,
  title         text,
  thumbnail_url text,
  updated_at    timestamptz not null default now()
);
insert into public.live_stream_status (is_live) values (false);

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

-- Reuse the generic trigger function defined in 00002_profiles_updated_at_trigger.sql.
create trigger trg_daily_content_set_updated_at before update on public.daily_content for each row execute function public.set_updated_at();
create trigger trg_announcements_set_updated_at before update on public.announcements for each row execute function public.set_updated_at();
create trigger trg_service_times_set_updated_at before update on public.service_times for each row execute function public.set_updated_at();
create trigger trg_prayer_focus_set_updated_at before update on public.prayer_focus for each row execute function public.set_updated_at();
create trigger trg_live_stream_status_set_updated_at before update on public.live_stream_status for each row execute function public.set_updated_at();
create trigger trg_events_set_updated_at before update on public.events for each row execute function public.set_updated_at();
create trigger trg_sermons_set_updated_at before update on public.sermons for each row execute function public.set_updated_at();
