# Phase 7 — Test Report (Prayer Requests)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–6.

## Automated tests

```
flutter test
...
All tests passed!
```
**224/224 passing** (up from Phase 6's 196 — 28 new tests this phase, no regressions).

**New this phase:**
- `prayer_requests_repository_impl_test.dart` — null-datasource branch across all five repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful my-request row → domain-entity mapping (including the `ministries(name)` join); a non-anonymous review row correctly mapping the joined `profiles!user_id(display_name)` to `requesterName`; an anonymous review row mapping a `null` joined profile to a `null` `requesterName` rather than throwing; `updateStatus` proven to send the enum's raw string value to the datasource.
- `my_prayer_requests_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `submit_prayer_request_view_model_test.dart` — `submit()`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions against a hand-written `FakePrayerRequestsRepository`, confirming both that an anonymous submission's `isAnonymous: true` argument reaches the repository call and that a successful submit updates `myPrayerRequestsProvider` — not just that the notifier's own state resolved.
- `prayer_request_decision_view_model_test.dart` — `setStatus()`/`submitReply()` against the fake repository, confirming each success re-fetches `prayerRequestsForReviewProvider` (call count goes from 1 to 2) and that `submitReply` forwards the correct `repliedBy` (the signed-in admin's own id).
- `prayer_request_form_test.dart` — renders the message field, anonymous toggle, and one ministry chip per fetched ministry; shows a validation error on an empty message rather than submitting; confirms toggling anonymous and submitting sends `isAnonymous: true` through to the repository.
- `prayer_request_tile_test.dart` — renders the message and status label; renders the ministry tag and admin reply only when present.
- `admin_prayer_request_tile_test.dart` — shows "Anonymous" for an anonymous request and the real name for a non-anonymous one; an admin sees status chips and a reply field, a non-admin (leader) sees a read-only status line and no reply field; tapping a status chip calls the repository; **tapping "Send Reply" with an empty or whitespace-only reply does not submit** — this test was added specifically because the first implementation had no such guard (see `BUGS_FIXED.md`).

One test-writing note, not a product bug: `prayer_request_form_test.dart`'s `wrap()` helper initially wrote `const MaterialApp(theme: AppTheme.light, ...)`, but `AppTheme.light` is a getter, not a compile-time constant, so the `const` there was rejected by the compiler — caught immediately by `flutter test`'s compile step, fixed by moving `const` to the `Scaffold` child instead (matching every other widget test's existing, non-const `MaterialApp` usage in this codebase).

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00015`/`00016` with no errors.
2. **Sample data seeded**: three `prayer_requests` rows (one ministry-tagged non-anonymous, one fully anonymous, one untagged non-anonymous).
3. **Insert-side security checks verified directly against the live backend, independent of the app UI** — this phase's first-of-its-kind check (Phase 6 only verified read/write scoping on *existing* rows, not the insert path):
   - A real account's attempt to insert a non-anonymous row carrying a *different* real user's `user_id` was rejected outright by RLS (`42501`).
   - An insert with `is_anonymous: true` but `user_id` set to the caller's own id was also rejected.
   - A properly-anonymous insert (`is_anonymous: true, user_id: null`) succeeded, and the resulting row's `user_id` was confirmed `null` via a direct database query, not just hidden by the client.
   - A legitimate non-anonymous self-insert succeeded, and a follow-up self-select correctly returned only that row — not the anonymous one the same account had also submitted, since an anonymous row is structurally invisible even to its own submitter.
4. **Leader read-only access verified**, using the same real-JWT-via-temporary-password methodology Phase 6 established: the seeded ministry leader's `select` for the review list correctly returned both their own submitted request (via `self_select`) and the ministry-tagged request from another account (via `leader_select`, with the requester's name correctly joined in) — but a `PATCH` attempting to change that tagged request's status affected **zero rows**, confirming leader access really is read-only, not merely hidden in the UI.
5. **Admin full access verified**, using a fresh throwaway account promoted to `admin` via direct SQL: the review query returned all three seeded rows, with the anonymous one correctly showing a `null` joined profile; `updateStatus`/`submitReply` (mirroring the app's exact calls) successfully moved the ministry-tagged request to `answered` with a reply, which is what now appears in that seed row.
6. **Non-admin, non-leader denial re-confirmed** (same pattern as Phase 6): a second fresh throwaway account with no admin role and no ministry leadership got an empty array from the review query.
7. **A genuine PostgREST/RLS subtlety was found and resolved during this verification**, not assumed away: requesting a return representation on an anonymous insert makes Postgres try to read the row back under `prayer_requests_self_select`, which can never match a null `user_id` — this surfaces as an RLS error on the insert call even though the row was actually written. Confirmed the app's own `PrayerRequestsRemoteDataSource.insertPrayerRequest` never chains `.select()` (so it is unaffected), and added a defensive code comment so a future edit doesn't reintroduce the issue. See `BUGS_FIXED.md`.
8. **All throwaway test accounts (admin and non-leader) were deleted after verification**, and the one dangling `replied_by` reference left behind by deleting the throwaway admin was nulled out first, so the live project's data is left clean — no test clutter beyond the intentional seed rows.
9. **The member-facing flow was confirmed on-device once the test device reconnected**, installed via `flutter build apk --debug --dart-define-from-file=env/dev.json` followed by a direct `adb install`: opened Prayer Requests from the dashboard tile (confirming the new grid tile renders correctly in the now-5-item, 2-column layout), confirmed the app bar shows only "My Requests" (not "Review Requests") when signed in as a plain member — proving `isAnyMinistryLeaderProvider`/the admin check correctly hide the nav entry — submitted a real, non-anonymous request tagged to "Worship Team," saw the confirmation SnackBar and the form reset, and confirmed the new row in the database with the correct `user_id`/`ministry_id`. "My Prayer Requests" then correctly showed both the new request (`Received`) and the earlier seed request this phase's backend verification had moved to `Answered` — status coloring, the ministry tag chip, and the admin's reply text all rendered exactly as designed.

## Not covered (documented, not silently skipped)

- **The leader/admin review screen's on-device visuals were not confirmed.** Doing so would require signing in on the device as the seeded ministry leader or an admin account, which wasn't done this phase — the review screen's underlying correctness (who sees what, who can act on what) is instead independently and rigorously proven directly against the live backend (see above), and its UI logic is covered by passing widget/provider tests.
- Category-less browsing was not a concern this phase (Prayer Requests has no categories of its own — only an optional ministry tag reusing the existing `ministriesProvider`).
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
