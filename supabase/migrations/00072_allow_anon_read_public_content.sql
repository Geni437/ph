-- Every SELECT policy in this database was written assuming the member
-- app always forced sign-in before showing any content -- true until the
-- "no login wall" change removed that forced redirect so guests can
-- browse Home/Messages/Bible/Plans/Give without an account. Nothing
-- actually updated these policies at the time, so every one of them still
-- says `to authenticated` only, not `anon`. The client-side change was a
-- no-op for an actual guest session: RLS silently returns zero rows for
-- every one of these tables to the `anon` role, which is exactly what
-- surfaced as "Plans is empty" -- it would have been equally empty for
-- sermons, the Give fund list, Live Service, and the Prophetic Seed
-- banner, not just Bible Study.
--
-- Widens read access to `anon` (in addition to `authenticated`) for the
-- tables that are genuine public content with no personal data in them --
-- the same set of tables the member app's guest-reachable screens
-- (Home/Messages/Bible/Plans/Give/Prophetic Seed) actually query. Nothing
-- with personal data (profiles, gifts, prayer submissions, etc.) is
-- touched -- those correctly still require a real signed-in session.
drop policy "bible_study_courses_select_published" on public.bible_study_courses;
create policy "bible_study_courses_select_published" on public.bible_study_courses
  for select to authenticated, anon using (is_published);

drop policy "bible_study_lessons_select_published_course" on public.bible_study_lessons;
create policy "bible_study_lessons_select_published_course" on public.bible_study_lessons
  for select to authenticated, anon using (
    exists (
      select 1 from public.bible_study_courses c
      where c.id = bible_study_lessons.course_id and c.is_published
    )
  );

drop policy "categories_select_authenticated" on public.categories;
create policy "categories_select_public" on public.categories
  for select to authenticated, anon using (true);

drop policy "funds_select_authenticated" on public.funds;
create policy "funds_select_public" on public.funds
  for select to authenticated, anon using (true);

drop policy "live_tv_segments_select_authenticated" on public.live_tv_segments;
create policy "live_tv_segments_select_public" on public.live_tv_segments
  for select to authenticated, anon using (true);

drop policy "seed_campaign_select_authenticated" on public.prophetic_seed_campaign;
create policy "seed_campaign_select_public" on public.prophetic_seed_campaign
  for select to authenticated, anon using (true);

drop policy "sermons_select_authenticated" on public.sermons;
create policy "sermons_select_public" on public.sermons
  for select to authenticated, anon using (true);

drop policy "service_times_select_authenticated" on public.service_times;
create policy "service_times_select_public" on public.service_times
  for select to authenticated, anon using (true);
