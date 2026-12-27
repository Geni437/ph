-- Awaken Connect: the church phone's outbox, the texts it receives (shared
-- inbox), its status, scheduled texts, team links, Sunday check-ins and
-- backup records. Kept on our own server so the busy, chatty data never
-- adds load to Supabase. Safe to re-run.

-- Texts the team queued for the church phone to send.
-- queued → sending (claimed) → sent | failed | unconfirmed (claimed, no result in 10 min).
-- skipped = the number opted out; cancelled = withdrawn before sending.
create table if not exists reach_outbox (
  id          uuid primary key default gen_random_uuid(),
  e164        text not null check (e164 ~ '^\+[0-9]{8,15}$'),
  name        text not null default '',
  body        text not null check (char_length(body) between 1 and 2000),
  state       text not null default 'queued'
              check (state in ('queued', 'sending', 'sent', 'failed', 'unconfirmed', 'skipped', 'cancelled')),
  error       text,
  from_user   text,
  from_name   text,
  reply_to    text,
  schedule_id uuid,
  claimed_at  timestamptz,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists reach_outbox_queued on reach_outbox (created_at) where state = 'queued';
create index if not exists reach_outbox_sending on reach_outbox (claimed_at) where state = 'sending';
create index if not exists reach_outbox_e164 on reach_outbox (e164, created_at desc);

-- Every text the church phone received.
create table if not exists reach_inbox (
  id          uuid primary key default gen_random_uuid(),
  e164        text not null,
  body        text not null,
  received_at timestamptz not null,
  kind        text check (kind in ('stop', 'registration')),
  created_at  timestamptz not null default now(),
  unique (e164, received_at, body)
);
create index if not exists reach_inbox_e164 on reach_inbox (e164, received_at desc);

-- When each team member last read a conversation.
create table if not exists reach_inbox_reads (
  e164    text not null,
  user_id text not null,
  read_at timestamptz not null default now(),
  primary key (e164, user_id)
);

-- Who on the team looks after a conversation.
create table if not exists reach_inbox_assign (
  e164       text primary key,
  user_id    text not null,
  user_name  text not null default '',
  updated_at timestamptz not null default now()
);

-- The church phone's last check-in (one row).
create table if not exists reach_phone_status (
  id          smallint primary key default 1 check (id = 1),
  battery     smallint,
  charging    boolean not null default false,
  network     text not null default 'none',
  sim_ready   boolean not null default false,
  carrier     text not null default '',
  pending     integer not null default 0,
  app_version text not null default '',
  last_seen   timestamptz not null default now()
);

-- Texts sent on a timetable: weekly (weekday 0 = Sunday) or on one date, at
-- a church-time HH:MM. Audience "visitors" is worked out at send time from
-- registrations that agreed; "list" is the snapshot saved with it.
create table if not exists reach_schedules (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(name) between 1 and 80),
  weekday    smallint check (weekday between 0 and 6),
  on_date    date,
  at_time    text not null check (at_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  audience   text not null check (audience in ('visitors', 'list')),
  recipients jsonb not null default '[]'::jsonb,
  body       text not null check (char_length(body) between 1 and 1000),
  active     boolean not null default true,
  created_by text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((weekday is null) <> (on_date is null))
);

-- One row per occurrence that went out ("schedule:<id>:<date>").
create table if not exists reach_schedule_runs (
  key         text primary key,
  schedule_id uuid not null,
  run_date    date not null,
  queued      integer not null default 0,
  created_at  timestamptz not null default now()
);

-- Outreach teams; their QR link is /welcome?team=<code>.
create table if not exists reach_teams (
  code       text primary key check (code ~ '^[a-z0-9-]{2,20}$'),
  name       text not null check (char_length(name) between 1 and 60),
  active     boolean not null default true,
  created_at timestamptz not null default now()
);
alter table reach_registrations add column if not exists team text;

-- Each person's check-in code (QR "AWAKEN:<code>"), one per number.
create table if not exists reach_codes (
  e164       text primary key,
  code       text not null unique check (code ~ '^[A-HJ-NP-Z2-9]{6}$'),
  name       text not null default '',
  created_at timestamptz not null default now()
);

-- Sunday check-ins; a repeat scan is kept but flagged, and not counted.
create table if not exists reach_checkins (
  id           uuid primary key default gen_random_uuid(),
  service_date date not null,
  e164         text not null,
  name         text not null default '',
  code         text,
  at           timestamptz not null default now(),
  by_user      text,
  by_name      text,
  repeat       boolean not null default false
);
create index if not exists reach_checkins_date on reach_checkins (service_date, e164);

-- Nightly encrypted backups of these tables, and recovery tests.
create table if not exists reach_backups (
  id         uuid primary key default gen_random_uuid(),
  kind       text not null check (kind in ('backup', 'test')),
  at         timestamptz not null default now(),
  file       text,
  size_bytes bigint,
  ok         boolean not null,
  detail     jsonb
);
