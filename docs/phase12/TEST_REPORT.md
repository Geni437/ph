# Phase 12 — Test Report (Bible Study Academy)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–11. One lint fixed before this was reached — see `BUGS_FIXED.md`.

## Automated tests

```
flutter test
...
All tests passed!
```
**367/367 passing** (up from Phase 11's 345 — 22 new tests this phase, no regressions).

**New this phase:**
- `bible_study_repository_impl_test.dart` — null-datasource branch across all four repository methods; a mocked `PostgrestException` → `ServerFailure` proof; row → `BibleStudyCourse`/`BibleStudyLesson` mappings; a completion-rows → `Set<String>` mapping; `setLessonCompleted` proven to call `insertCompletion` when `completed: true` and `deleteCompletion` when `completed: false`.
- `course_progress_provider_test.dart` — combines fixture courses/lessons/completed-ids into the expected `CourseProgress` list, including the zero-completed case — the dedicated test `habitProgressProvider` never got in Phase 9 (that provider was only ever exercised indirectly via `habit_tile_test.dart`).
- `lesson_completion_view_model_test.dart` — `setCompleted()`'s `AsyncLoading` → `AsyncData` transition, sends the correct `lessonId`, updates `myCompletedLessonIdsProvider`; `AsyncError` on failure — mirrors `check_in_view_model_test.dart`.
- `bible_study_course_tile_test.dart` — renders title, description, and the "X of Y lessons complete" text (including the zero-completed case); invokes `onTap`.
- `bible_study_lesson_tile_test.dart` — renders title and scripture reference; omits the reference row when there is none; shows a filled check icon only when completed, an outline icon only when not; invokes `onTap`.

No dedicated tests for `bibleStudyCoursesProvider`/`bibleStudyLessonsProvider`/`myCompletedLessonIdsProvider` individually — consistent with Growth Tracker's own precedent (`growthHabitsProvider`/`myHabitLogDatesProvider` aren't separately tested either), since they're plain fetches exercised end-to-end via the derived-provider and widget tests above.

One test-writing issue caught and fixed, not a product bug: the fake repository's `testLesson1`/`testLesson2` fixtures initially referenced `testCourse.id` inside their own `const` declarations, hitting the same "Freezed getter access not const-foldable through a full const literal" compile error Phase 6 first found — fixed the same way, by inlining the literal `'c1'` instead of referencing another const's property.

## Manual / live-backend verification

Verified with three real throwaway accounts (a member, an unrelated second member, and a promoted admin) via direct `curl` calls against the live PostgREST API with real JWTs — the established methodology since Phase 6 — cleaned up afterward.

1. **Migrations applied for real** via the Management API SQL endpoint, recorded into `supabase_migrations.schema_migrations` to keep the CLI's bookkeeping consistent with prior phases.
2. **Any authenticated member reads the course catalog and its lessons** — confirmed with the plain member account.
3. **A non-admin's attempt to insert a new course is rejected** (`42501`).
4. **The member marks a lesson complete**; their own self-select immediately confirms it.
5. **An unrelated second member's identical query, filtered to the first member's `user_id`, returns `[]`** — not merely filtered out of a broader list, genuinely unreadable.
6. **A real admin's identical query also returns `[]`** — the specific proof this phase was designed to re-establish: `bible_study_lesson_progress` has no admin visibility at all, matching `growth_habit_logs`' Phase 9 design, not the admin-conditional or admin-all shapes every other phase's tables use.
7. **The second member's attempt to insert a completion row on the first member's behalf is rejected** (`42501`) — impersonation-proof, the same check every prior phase's owner-scoped insert policy has needed.
8. **The member un-marks the lesson (delete)**; a follow-up self-select confirms it's gone.
9. **All three throwaway accounts were deleted afterward**, confirmed `remaining: 0`.

**On-device verification** (a real connected Android device, `flutter build apk --debug --dart-define-from-file=env/dev.json`, installed and launched against the live project, logged in as the real "Macveren" account): the full lifecycle was captured by screenshot in one continuous pass — the "Bible Study" dashboard tile opens the courses list, which correctly rendered the seeded "Foundations of Faith" course; opening it showed all three lessons with unfilled check circles; opening the "Living by Faith" lesson showed its scripture reference and body correctly, with an unchecked "Mark as complete" checkbox; tapping it toggled the checkbox on; navigating back to the lessons list showed "Living by Faith" with a filled green checkmark; navigating back further to the courses list showed the progress bar and text correctly updated to "1 of 3 lessons complete" — live, direct confirmation that `courseProgressProvider`'s derived count tracks real toggles end-to-end through the actual UI, not just in a provider test. The test completion was deleted from the live database afterward to restore the seed data to its intended clean (0 of 3 complete) state.

This session hit the same device/touch friction documented in every phase since 8 (a lock-screen swipe interpreted as an in-app back-navigation gesture, and a subsequent over-shoot back navigation that exited to the home screen's app drawer) — worked around by relaunching and re-navigating from the dashboard each time, the same recipe every prior phase's device session has used, rather than assuming the stray navigation indicated an app bug.

## Not covered (documented, not silently skipped)

- **The admin write path on `bible_study_courses`/`bible_study_lessons` (`admin_all`) was verified only by confirming the non-admin case is rejected**, not by a real admin successfully inserting/updating a course or lesson — there is no in-app admin authoring UI this phase (by design, see `ARCHITECTURE_SUMMARY.md`), so this would only be exercisable via a further raw-API admin call, which wasn't performed. The policy is identical in shape to `growth_habits_admin_all`/`dream_tags_admin_all`, already proven correct in those phases.
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
