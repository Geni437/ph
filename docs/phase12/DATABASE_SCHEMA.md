# Phase 12 — Database Schema (Bible Study Academy)

Two new migrations, three new tables, no new security-definer helper (reuses `public.is_admin()` and `public.set_updated_at()`). **Both have been applied to the live project** (`bgtnvenbjrnplmsajzly`, via the Management API SQL endpoint — the same workaround every phase since Phase 11 has used, since `supabase db push` cannot authenticate against the pooler in this environment) and verified with real, live account round-trips — see `TEST_REPORT.md`.

## `00026_create_bible_study_tables.sql`

```sql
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

create table public.bible_study_lesson_progress (
  id           uuid primary key default gen_random_uuid(),
  lesson_id    uuid not null references public.bible_study_lessons (id) on delete cascade,
  user_id      uuid not null references public.profiles (id) on delete cascade,
  completed_at timestamptz not null default now(),
  unique (lesson_id, user_id)
);

create trigger trg_bible_study_courses_set_updated_at before update on public.bible_study_courses for each row execute function public.set_updated_at();
create trigger trg_bible_study_lessons_set_updated_at before update on public.bible_study_lessons for each row execute function public.set_updated_at();
```
`bible_study_lesson_progress` has no date column, unlike `growth_habit_logs`' `log_date` — existence of the row alone means "completed," since a lesson is either done or not, not a daily-repeatable habit. No tag/category system, and no anonymity concept (a lesson has no author to hide).

## `00027_bible_study_rls_policies.sql`

```sql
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
```

No new `profiles` policy needed this phase — courses/lessons are anonymous catalog content, and progress is private to the owner, so nothing here ever needs to expose one member's identity to another.

## Live verification summary (see `TEST_REPORT.md` for the full sequence)

Verified with three real throwaway accounts (a member, an unrelated second member, and a promoted admin): any authenticated member reads the course/lesson catalog; a non-admin's attempt to insert a new course is rejected (`42501`); the member's own completion insert/select round-trips correctly; the unrelated second member's identical query for the first member's `user_id` returns `[]`; **a real admin's identical query also returns `[]`** — confirming `bible_study_lesson_progress` has no admin visibility at all, matching `growth_habit_logs`' design; the second member's attempt to insert a completion row on the first member's behalf is rejected (`42501`); the member's own delete (un-marking a lesson) succeeds and is confirmed gone. All three throwaway accounts were deleted afterward, confirmed `remaining: 0`.

## Sample data inserted this phase

One course ("Foundations of Faith") with three lessons ("Who Is God?", "The Gospel", "Living by Faith"), each with a scripture reference and a short devotional body — via the same Management API SQL pattern every prior phase's catalog seeding used. **This is placeholder/test content**, not the client's real curriculum — see `KNOWN_ISSUES.md`.
