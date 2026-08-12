# Phase 9 — Test Report (Spiritual Growth Tracker)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–8.

## Automated tests

```
flutter test
...
All tests passed!
```
**271/271 passing** (up from Phase 8's 249 — 22 new tests this phase, no regressions).

**New this phase:**
- `calculate_streak_test.dart` — the first pure, dependency-free unit test suite in this codebase: an empty set is a streak of 0; checked today only is 1; checked today and yesterday is 2; not-checked-today-but-checked-yesterday still counts (the grace period); a gap breaks the streak back to just today's count; neither today nor yesterday checked is 0; time-of-day components on the input `DateTime`s are ignored when comparing dates. All seven passed on the first run.
- `growth_tracker_repository_impl_test.dart` — null-datasource branch across all three repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a habit row → `GrowthHabit` mapping; a log row (`log_date` as a bare date string) → `HabitLogDate` mapping, confirming the year/month/day components parse correctly; `setCheckedIn` proven to call `insertCheckIn` when `checked: true` and `deleteCheckIn` when `checked: false`.
- `habit_progress_provider_test.dart` — combines fake habits and fake log dates (today + yesterday for one habit, nothing for the other) into the expected `isCheckedToday`/`currentStreak` pair per habit, proving the derived-provider wiring end-to-end rather than testing `calculateStreak` a second time in isolation.
- `check_in_view_model_test.dart` — `setCheckedIn(checked: true)`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions, confirming success actually updates `myHabitLogDatesProvider` (not just that the call resolved) and that failure surfaces as a `ServerFailure`.
- `habit_tile_test.dart` — renders the habit name/description; shows "Start your streak today" at a streak of 0 and "N-day streak" above it; the `Checkbox`'s `value` reflects `isCheckedToday`; tapping it calls `setCheckedIn` on the repository with the correct `habitId`.

No test-writing mistakes this phase (continuing Phase 8's clean run) — every new test file compiled and passed on its first attempt, including the pure `calculateStreak` suite, which needed no Riverpod/widget scaffolding at all and was the fastest test suite to write and run in this codebase to date.

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00019`/`00020` with no errors.
2. **Sample data seeded**: three `growth_habits` rows.
3. **Check-in and duplicate-prevention verified**: a real account's check-in on Bible Reading for today succeeded; the same account's second check-in attempt for the same habit/day was rejected with a `23505` unique-violation, not silently duplicated.
4. **A genuine 3-day streak was built and confirmed**: two backdated rows (yesterday, the day before) were inserted directly, and a follow-up fetch — using the exact query shape `getMyLogRows` uses — returned all three dates correctly for that account.
5. **The three-way privacy proof, this phase's central verification** (see `ARCHITECTURE_SUMMARY.md`/`DATABASE_SCHEMA.md` for why this matters more here than in any prior phase):
   - The account's own logs were fully visible to itself.
   - A second real, unrelated account querying the table with no filter got back an empty array — the first account's rows are invisible, not just absent from that account's own result set.
   - **A third real account, promoted to `admin` via direct SQL, querying explicitly for the first account's `user_id`, also got back an empty array** — proving the deliberate absence of an `admin_all` policy actually holds under a real admin session, not merely that no policy exists in the SQL file.
6. **Insert-side impersonation verified blocked**: the second account's attempt to insert a log row under the first account's `user_id` was rejected by RLS (`42501`).
7. **Un-checking verified as a real deletion**: the first account un-checked today's Bible Reading entry; a follow-up query confirmed the row was gone, then it was re-checked to leave a clean 3-day-streak demo state.
8. **The full flow was confirmed on-device**, installed via `flutter build apk --debug --dart-define-from-file=env/dev.json` and `adb install`, signed in as the "Macveren" account: the dashboard grid's new "Growth Tracker" tile opened a list of all three habits, each showing "Start your streak today"; tapping a habit's checkbox checked it in and updated its text to "1-day streak" live; a follow-up database query confirmed all three habits were genuinely checked in under that account for today; unchecking two of them back off was confirmed both visually (reverting to "Start your streak today") and via a database query showing exactly one remaining row, matching the UI exactly.
9. **All throwaway test accounts used for the privacy/impersonation checks were deleted after verification**, leaving the live project's data at the intentional seed habits plus the two real accounts' genuine check-in activity from this session.

## Not covered (documented, not silently skipped)

- No history/calendar view exists this phase (`KNOWN_ISSUES.md` #2), so there was nothing to verify beyond the current-streak number already covered above.
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
