-- Academy live classes: the office schedules a class on a course day, the
-- teacher goes live from the desktop admin, members join from Prayer Watch.
-- Members read classes of published courses; admins schedule, edit and
-- cancel. The media API sets status live/ended with the teacher's (admin)
-- sign-in when the class starts and stops.
create table public.bible_study_live_classes (
  id          uuid primary key default gen_random_uuid(),
  course_id   uuid not null references public.bible_study_courses (id) on delete cascade,
  lesson_id   uuid not null references public.bible_study_lessons (id) on delete cascade,
  title       text not null check (char_length(trim(title)) between 1 and 150),
  starts_at   timestamptz not null,
  minutes     integer not null default 60 check (minutes between 5 and 480),
  teacher_id  uuid references public.profiles (id) on delete set null,
  status      text not null default 'scheduled'
              check (status in ('scheduled', 'live', 'ended', 'cancelled')),
  started_at  timestamptz,
  ended_at    timestamptz,
  created_at  timestamptz not null default now()
);
create index bible_study_live_classes_starts_idx on public.bible_study_live_classes (starts_at);
create index bible_study_live_classes_course_idx on public.bible_study_live_classes (course_id);

-- The day must belong to the class's course.
create function public.bible_study_live_class_day_check() returns trigger
language plpgsql as $$
begin
  if not exists (
    select 1 from public.bible_study_lessons l
    where l.id = new.lesson_id and l.course_id = new.course_id
  ) then
    raise exception 'The day must belong to the class''s course';
  end if;
  return new;
end $$;
create trigger bible_study_live_class_day_check
  before insert or update of course_id, lesson_id on public.bible_study_live_classes
  for each row execute function public.bible_study_live_class_day_check();

alter table public.bible_study_live_classes enable row level security;
create policy "bible_study_live_classes_select_published_course" on public.bible_study_live_classes
  for select to authenticated using (
    exists (
      select 1 from public.bible_study_courses c
      where c.id = bible_study_live_classes.course_id and c.is_published
    )
  );
create policy "bible_study_live_classes_admin_all" on public.bible_study_live_classes
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- Part A follow-up: the bucket is public, so files open by URL without this
-- policy; dropping it stops anyone listing draft PDF names.
drop policy if exists "course_resources_select_public" on storage.objects;
