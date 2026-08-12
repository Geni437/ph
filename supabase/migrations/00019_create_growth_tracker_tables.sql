create table public.growth_habits (
  id          uuid primary key default gen_random_uuid(),
  name        text not null check (char_length(trim(name)) between 1 and 100),
  description text,
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- One row per (habit, member, calendar day) — `date`, not `timestamptz`,
-- because a streak is inherently day-granular; storing a bare date
-- makes "did they check in today" and "how many consecutive days" both
-- simple equality/arithmetic rather than needing to normalize a
-- timestamp's time-of-day away on every read.
create table public.growth_habit_logs (
  id          uuid primary key default gen_random_uuid(),
  habit_id    uuid not null references public.growth_habits (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  log_date    date not null,
  created_at  timestamptz not null default now(),
  unique (habit_id, user_id, log_date)
);

create trigger trg_growth_habits_set_updated_at before update on public.growth_habits for each row execute function public.set_updated_at();
