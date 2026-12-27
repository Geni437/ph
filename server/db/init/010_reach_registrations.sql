-- Awaken Reach registrations from the QR welcome page, the automatic texts
-- already sent (one key per text), and the numbers that asked for no more
-- texts. Kept on our own server so visitors never touch Supabase. Safe to
-- re-run.
create table if not exists reach_registrations (
  id           uuid primary key default gen_random_uuid(),
  kind         text not null check (kind in ('visitor', 'partner')),
  name         text not null check (char_length(name) between 1 and 80),
  e164         text not null check (e164 ~ '^\+[0-9]{8,15}$'),
  birth_month  smallint check (birth_month between 1 and 12),
  birth_day    smallint check (birth_day between 1 and 31),
  welcome_ok   boolean not null default false,
  invite_ok    boolean not null default false,
  partner_type text check (partner_type in ('monthly', 'once')),
  pledge_cents integer check (pledge_cents is null or pledge_cents >= 0),
  pledge_day   smallint check (pledge_day between 1 and 31),
  texts_ok     boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  imported_at  timestamptz,
  ip_hash      text,
  check ((birth_month is null) = (birth_day is null))
);
create index if not exists reach_registrations_e164 on reach_registrations (e164, created_at desc);
create index if not exists reach_registrations_pending on reach_registrations (created_at) where imported_at is null;

create table if not exists reach_texts_sent (
  key     text primary key,
  sent_at timestamptz not null default now()
);

create table if not exists reach_optouts (
  e164       text primary key,
  source     text not null default 'team',
  created_at timestamptz not null default now()
);
