-- Events: extends the lightweight `events` table Phase 2 created, rather
-- than replacing it, exactly as that migration's comment anticipated.
-- A distinct `event_categories` table (not live_church's `categories`)
-- keeps the two features' taxonomies decoupled.

create table public.event_categories (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 60),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.events
  add column description text,
  add column category_id uuid references public.event_categories (id);

-- One row per user per event. Changing your mind updates the row rather
-- than deleting it, so a "not going" response is still a real, queryable
-- answer, not a gap.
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

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_event_categories_set_updated_at before update on public.event_categories for each row execute function public.set_updated_at();
create trigger trg_event_rsvps_set_updated_at before update on public.event_rsvps for each row execute function public.set_updated_at();
