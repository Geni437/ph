# Phase 12 — Architecture Summary (Bible Study Academy)

## Scope

A structured-learning feature: an admin-curated set of courses, each containing an ordered list of lessons a member reads and can mark complete, with a simple per-course progress indicator. No detailed spec for this phase survived from the original brief (the same situation every phase since Phase 4 has been in). Scope was confirmed directly with the client via clarifying questions before implementation:
- **Content structure**: courses containing ordered lessons, not a flat list — the "academy" shape.
- **Lesson format**: rich text body only — title, an optional scripture reference, and a text body. No video this phase.
- **Progress tracking**: yes — a member can mark each lesson complete; the course list shows "X of Y lessons complete."
- **Content management**: admin-managed via direct SQL for now, the same standing pattern as Dream Tags/Growth Habits/Ministry Categories — no in-app authoring UI this phase.

## This phase is Growth Tracker's shape, one level deeper

Growth Tracker (Phase 9) established "an admin-managed catalog the member checks off, with a derived progress view computed client-side from two already-fetched lists." Bible Study Academy is the identical shape, extended by one level of nesting (courses → lessons, instead of just habits):

| Growth Tracker | Bible Study Academy |
|---|---|
| `growth_habits` (catalog) | `bible_study_courses` (catalog) |
| — | `bible_study_lessons` (catalog, FK to course, has a body) |
| `growth_habit_logs` (owner-only, no admin) | `bible_study_lesson_progress` (owner-only, no admin) |
| `GrowthHabit` | `BibleStudyCourse`, `BibleStudyLesson` |
| `HabitLogDate` (raw fetch) | `Set<String>` of completed lesson ids (raw fetch, simpler — no date dimension) |
| `HabitProgress` (pure derived) | `CourseProgress` (pure derived) |
| `CheckInViewModel(habitId).setCheckedIn({checked})` | `LessonCompletionViewModel(lessonId).setCompleted({completed})` |
| `HabitTile` (`CheckboxListTile`) | `BibleStudyLessonTile` (checkmark icon), `BibleStudyCourseTile` (progress bar + text) |

Same reasoning as Growth Tracker's own `getMyLogDates` doc comment ("across all habits in one fetch — avoids one query per habit"): `getLessons()` fetches **every** lesson across **every** course in one query, rather than embedding a count aggregate on the courses query plus lazy per-course fetches. Lesson bodies are devotional-length text, not large, so this stays simple. The course-lessons screen and the lesson-detail screen both just filter/find within this same already-fetched list — no second query, no new round trip when opening a course or a lesson.

## `CourseProgress` — the same "derive from already-fetched lists" shape as `HabitProgress`

`courseProgressProvider` is a pure, synchronous, non-async `@riverpod` function (not a `Future`), combining `bibleStudyCoursesProvider`, `bibleStudyLessonsProvider`, and `myCompletedLessonIdsProvider` client-side into a `List<CourseProgress>` — one derived record per course with `totalLessons`/`completedLessons` counted from the already-fetched lesson list, cross-referenced against the completed-ids set. This is the exact shape `habitProgressProvider` established, extended from "one flat list of habits" to "one flat list of lessons, grouped by `courseId`."

## `bible_study_lesson_progress` deliberately has no admin visibility — reused from Phase 9, verified again

Like `growth_habit_logs`, this table's only RLS policy is `owner_all` (`using (auth.uid() = user_id)`) — there is no `admin_all` policy at all. A member's own progress through a course is personal, not something even an admin can see. This was live-verified this phase with three real throwaway accounts (a member, an unrelated second member, and a promoted admin): the member's own row is visible only to themselves — both the unrelated second member's and the real admin's identical query for that same `user_id` returned `[]`. This is the same three-way privacy proof Growth Tracker's own tables were designed around, now confirmed a second time on a structurally identical table.

## No new `profiles` visibility policy needed

Unlike Phase 6 (ministry leaders), Phase 7 (prayer request leaders), Phase 8/11 (wall posters/testimony authors), this phase introduces no new "who can see whose name" requirement — courses and lessons are anonymous catalog content with no author exposed to other members, and completion progress is private to the owner. This is the first content-bearing phase since Phase 9 that needed zero `profiles` policy changes.

## New Flutter feature: `lib/features/bible_study/`

- **Domain**: `BibleStudyCourse` (id, title, description?), `BibleStudyLesson` (id, courseId, title, body, sortOrder, scriptureReference?), `CourseProgress` (course, totalLessons, completedLessons — pure derived). `BibleStudyRepository`: `getCourses()`, `getLessons()` (all lessons, all courses, one fetch), `getMyCompletedLessonIds(userId)` → `Set<String>`, `setLessonCompleted({userId, lessonId, completed})` (insert-if-true/delete-if-false, the same toggle shape as `setCheckedIn`).
- **Data**: `BibleStudyRemoteDataSource` + `BibleStudyRepositoryImpl`, mirroring `GrowthTrackerRemoteDataSource`/`GrowthTrackerRepositoryImpl` file-for-file — no duplicate query bodies this time (each of the four datasource methods is genuinely distinct, unlike Phase 11's `getPublicTestimonyRows`/`getReviewTestimonyRows` pair).
- **Presentation**: `bibleStudyCoursesProvider`, `bibleStudyLessonsProvider`, `myCompletedLessonIdsProvider` (plain fetches); `courseProgressProvider` (pure derived list); `LessonCompletionViewModel(lessonId)` (family, invalidates `myCompletedLessonIdsProvider` on success).
- **Widgets**: `BibleStudyCourseTile` (title, description, a `LinearProgressIndicator` plus "X of Y lessons complete" text), `BibleStudyLessonTile` (title, scripture reference if set, a filled/unfilled check icon reflecting completion — the same "bare status icon conveys state, no extra semantics wrapper" convention `PrayerWallPostTile`'s anonymous/named icon and `DreamEntryTile`'s share icon already established).
- **Screens**: `BibleStudyCoursesScreen` (the dashboard tile's destination), `CourseLessonsScreen` (receives the `BibleStudyCourse` via go_router `extra`, filters the already-fetched lesson list by `courseId`), `LessonDetailScreen` (receives the `BibleStudyLesson` via `extra`, shows scripture reference + body + a `CheckboxListTile` toggle — the same accessibility reasoning `HabitTile` used for pairing a label with its control).
- **Routing**: `AppRoutes.bibleStudy` (`/bible-study`), `.bibleStudyCourse(courseId)` (`/bible-study/$courseId`), `.bibleStudyLesson(courseId, lessonId)` (`/bible-study/$courseId/$lessonId`) — the first two-level-deep dynamic route nesting in this codebase (`:courseId/:lessonId`), with no literal-vs-dynamic ordering concern since neither level has a sibling literal route.
- **Wiring**: `NavigationCardsGrid`'s 9th tile, "Bible Study" (`Icons.menu_book_outlined`).

## What's different about this phase's verification

This is the first phase since Growth Tracker (Phase 9) to re-run that exact three-way privacy proof (self / unrelated member / admin, all on the same personal-progress table) rather than a two-way one — deliberately, since `bible_study_lesson_progress` reuses the identical "no admin_all at all" design. It's also the first phase with zero product-code bugs found in code review (the same "clean pass" Phase 8 had) — no duplicate code, no `Row` overflow risk, nothing flagged — likely because it so closely mirrors an already-reviewed, already-live-verified prior feature rather than introducing a new interaction shape.
