-- 24/7 radio (server/radio), built like the TV channel. Uploaded audio with
-- content_type 'radio_track' plays in rotation whenever nothing else is on.

-- The weekly programme. An entry repeats weekly (day_of_week, 0 = Sunday) or airs
-- once (air_date), never both; start_time is local wall-clock time in the station's
-- time zone (RADIO_TIMEZONE, else the database's TimeZone setting).
-- A recorded entry plays its media item (cut off by the next entry's start). A live
-- entry (is_live, no media item) marks when a presenter or the service is expected
-- live; until someone actually goes live, the rotation keeps playing.
create table if not exists radio_schedule (
  id uuid primary key default gen_random_uuid(),
  title text not null check (length(trim(title)) > 0),
  description text,
  media_item_id uuid references media_items(id) on delete cascade,
  is_live boolean not null default false,
  day_of_week smallint check (day_of_week between 0 and 6),
  air_date date,
  start_time time not null,
  -- How long a live entry is expected to last, for the members' programme guide.
  duration_minutes integer check (duration_minutes between 1 and 1440),
  created_at timestamptz not null default now(),
  constraint radio_schedule_weekly_or_once check ((day_of_week is null) <> (air_date is null)),
  constraint radio_schedule_live_or_recorded check (is_live = (media_item_id is null))
);

create index if not exists radio_schedule_day_of_week_idx on radio_schedule (day_of_week);
create index if not exists radio_schedule_air_date_idx on radio_schedule (air_date);

-- One row of station settings, set from the admin app.
-- follow_studio: while the Broadcast Studio is live, the radio carries its sound.
create table if not exists radio_settings (
  id smallint primary key default 1 check (id = 1),
  follow_studio boolean not null default false,
  updated_at timestamptz not null default now()
);
insert into radio_settings (id) values (1) on conflict do nothing;

-- What the station is airing, written by server/radio whenever it changes, read by
-- GET /api/radio/now for the apps.
create table if not exists radio_now (
  id smallint primary key default 1 check (id = 1),
  kind text not null default 'off' check (kind in ('live', 'studio', 'scheduled', 'rotation', 'off')),
  title text not null default '',
  media_item_id uuid,
  schedule_id uuid,
  started_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
insert into radio_now (id) values (1) on conflict do nothing;
