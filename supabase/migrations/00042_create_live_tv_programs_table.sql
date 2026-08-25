-- Live TV's weekly program guide — deliberately separate from
-- service_times (kept as-is, untouched by this migration): a genuine
-- TV-channel-style schedule where each slot has a title/description and
-- is flagged as either a live broadcast (is_live) or pre-scheduled
-- content, not just a bare day/time/label. `live_stream_status`
-- (unchanged) still drives what's actually playing in the live view
-- right now; this table drives the "what's on this week" guide beside it.

create table public.live_tv_programs (
  id           uuid primary key default gen_random_uuid(),
  title        text not null check (char_length(trim(title)) between 1 and 120),
  description  text,
  day_of_week  smallint not null check (day_of_week between 0 and 6),
  start_time   time not null,
  end_time     time,
  is_live      boolean not null default false,
  sort_order   integer not null default 0,
  is_active    boolean not null default true,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on public.live_tv_programs (day_of_week, start_time);

-- Reuse the generic trigger function from 00002_profiles_updated_at_trigger.sql.
create trigger trg_live_tv_programs_set_updated_at before update on public.live_tv_programs for each row execute function public.set_updated_at();

alter table public.live_tv_programs enable row level security;

-- Same shape as service_times_select_authenticated/service_times_admin_all.
create policy "live_tv_programs_select_authenticated" on public.live_tv_programs
  for select to authenticated using (true);

create policy "live_tv_programs_admin_all" on public.live_tv_programs
  for all to authenticated
  using (public.is_admin(auth.uid()))
  with check (public.is_admin(auth.uid()));
