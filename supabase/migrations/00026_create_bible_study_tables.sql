create table public.bible_study_courses (
  id          uuid primary key default gen_random_uuid(),
  title       text not null check (char_length(trim(title)) between 1 and 150),
  description text,
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.bible_study_lessons (
  id                  uuid primary key default gen_random_uuid(),
  course_id           uuid not null references public.bible_study_courses (id) on delete cascade,
  title               text not null check (char_length(trim(title)) between 1 and 150),
  scripture_reference text,
  body                text not null check (char_length(trim(body)) between 1 and 20000),
  sort_order          integer not null default 0,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

-- One row per (lesson, member) — existence alone means "completed"; no
-- date dimension needed here, unlike growth_habit_logs' streak-driven
-- `log_date`, since a lesson is either done or not, not a daily habit.
create table public.bible_study_lesson_progress (
  id           uuid primary key default gen_random_uuid(),
  lesson_id    uuid not null references public.bible_study_lessons (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  completed_at timestamptz not null default now(),
  unique (lesson_id, user_id)
);

create trigger trg_bible_study_courses_set_updated_at before update on public.bible_study_courses for each row execute function public.set_updated_at();
create trigger trg_bible_study_lessons_set_updated_at before update on public.bible_study_lessons for each row execute function public.set_updated_at();
