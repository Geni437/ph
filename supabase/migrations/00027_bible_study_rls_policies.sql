alter table public.bible_study_courses enable row level security;
create policy "bible_study_courses_select_authenticated" on public.bible_study_courses
  for select to authenticated using (true);
create policy "bible_study_courses_admin_all" on public.bible_study_courses
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

alter table public.bible_study_lessons enable row level security;
create policy "bible_study_lessons_select_authenticated" on public.bible_study_lessons
  for select to authenticated using (true);
create policy "bible_study_lessons_admin_all" on public.bible_study_lessons
  for all to authenticated
  using (public.is_admin(auth.uid())) with check (public.is_admin(auth.uid()));

-- Personal progress — private to the member only, the same deliberate
-- "no admin_all at all" shape growth_habit_logs established in Phase 9.
alter table public.bible_study_lesson_progress enable row level security;
create policy "bible_study_lesson_progress_owner_all" on public.bible_study_lesson_progress
  for all to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
