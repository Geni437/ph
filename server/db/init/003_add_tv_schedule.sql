-- Phase 5 (24/7 TV channel). Any ready media_items row can be scheduled; rows with
-- content_type 'tv_filler' loop whenever nothing is scheduled.
alter table media_items drop constraint media_items_content_type_check;
alter table media_items add constraint media_items_content_type_check
  check (content_type in ('sermon', 'message', 'other', 'radio_track', 'tv_filler'));

-- An entry either repeats weekly (day_of_week, 0 = Sunday) or airs once (air_date),
-- never both. start_time is local wall-clock time in the channel's time zone
-- (TV_TIMEZONE in server/tv, else the database's TimeZone setting).
-- A programme plays its full length unless the next entry's start cuts it off.
create table if not exists tv_schedule (
  id uuid primary key default gen_random_uuid(),
  media_item_id uuid not null references media_items(id) on delete cascade,
  day_of_week smallint check (day_of_week between 0 and 6),
  air_date date,
  start_time time not null,
  created_at timestamptz not null default now(),
  constraint tv_schedule_weekly_or_once check ((day_of_week is null) <> (air_date is null))
);

create index if not exists tv_schedule_day_of_week_idx on tv_schedule (day_of_week);
create index if not exists tv_schedule_air_date_idx on tv_schedule (air_date);
