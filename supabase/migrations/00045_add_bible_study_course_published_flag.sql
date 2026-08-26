-- Bible Study courses now have a real draft/published lifecycle: an
-- admin can create a course and add its days first, then explicitly
-- publish it once it's ready, instead of it being visible to every
-- member the moment the course row exists (mid-edit, zero days).
-- New rows default to draft (false); existing rows are backfilled to
-- true so nothing already visible to members disappears.
alter table public.bible_study_courses add column is_published boolean not null default false;
update public.bible_study_courses set is_published = true;

drop policy "bible_study_courses_select_authenticated" on public.bible_study_courses;
create policy "bible_study_courses_select_published" on public.bible_study_courses
  for select to authenticated using (is_published);
-- bible_study_courses_admin_all (unchanged) already grants admins full
-- select access as a separate permissive policy, drafts included.

-- Lessons/days belong to a course but carry no publish flag of their
-- own -- visibility follows the parent course's.
drop policy "bible_study_lessons_select_authenticated" on public.bible_study_lessons;
create policy "bible_study_lessons_select_published_course" on public.bible_study_lessons
  for select to authenticated using (
    exists (
      select 1 from public.bible_study_courses c
      where c.id = bible_study_lessons.course_id and c.is_published
    )
  );
