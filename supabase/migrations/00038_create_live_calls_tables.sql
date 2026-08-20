-- Live Calls / Video Ministry: 1-on-1 pastoral call requests and
-- admin-hosted group video sessions. Both tables created together for
-- schema stability even though group calls ship in a later phase.

-- One row per requested 1-on-1 call. "Upcoming"/"Active"/"Completed" are
-- deliberately not stored as extra status values — they're derived from
-- call_started_at/call_ended_at against the 4-value status below, the
-- same way the client and admin dashboard both compute it:
--   pending     -> status = 'pending'
--   upcoming    -> status = 'approved' and call_started_at is null
--   active      -> call_started_at is not null and call_ended_at is null
--   completed   -> call_ended_at is not null
--   cancelled   -> status in ('declined', 'cancelled')
create table public.call_requests (
  id                       uuid primary key default gen_random_uuid(),
  requester_id             uuid not null references public.profiles (id) on delete cascade,
  assigned_admin_id        uuid references public.profiles (id) on delete set null,
  preferred_time           timestamptz not null,
  scheduled_time           timestamptz,
  previous_scheduled_time  timestamptz,
  reason                   text not null check (char_length(trim(reason)) between 1 and 1000),
  status                   text not null default 'pending' check (status in ('pending', 'approved', 'declined', 'cancelled')),
  call_started_at          timestamptz,
  call_ended_at            timestamptz,
  decided_by               uuid references public.profiles (id),
  decided_at               timestamptz,
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now()
);
create index on public.call_requests (status);
create index on public.call_requests (requester_id);
create index on public.call_requests (assigned_admin_id);

-- One row per admin-created group video session.
create table public.group_calls (
  id                uuid primary key default gen_random_uuid(),
  title             text not null check (char_length(trim(title)) between 1 and 120),
  description       text,
  created_by        uuid not null references public.profiles (id),
  scheduled_time    timestamptz not null,
  max_participants  integer check (max_participants is null or max_participants > 0),
  is_open           boolean not null default false,
  status            text not null default 'scheduled' check (status in ('scheduled', 'cancelled')),
  call_started_at   timestamptz,
  call_ended_at     timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- One row per (group_call, user). Mirrors ministry_members: re-requesting
-- after a decline upserts the same row back to 'pending' rather than
-- inserting a duplicate; leaving deletes the row outright.
create table public.group_call_participants (
  id             uuid primary key default gen_random_uuid(),
  group_call_id  uuid not null references public.group_calls (id) on delete cascade,
  user_id        uuid not null references public.profiles (id) on delete cascade,
  status         text not null default 'pending' check (status in ('pending', 'approved', 'declined', 'left')),
  joined_at      timestamptz,
  left_at        timestamptz,
  decided_by     uuid references public.profiles (id),
  decided_at     timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (group_call_id, user_id)
);
create index on public.group_call_participants (group_call_id);
create index on public.group_call_participants (user_id, status);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_call_requests_set_updated_at before update on public.call_requests for each row execute function public.set_updated_at();
create trigger trg_group_calls_set_updated_at before update on public.group_calls for each row execute function public.set_updated_at();
create trigger trg_group_call_participants_set_updated_at before update on public.group_call_participants for each row execute function public.set_updated_at();
