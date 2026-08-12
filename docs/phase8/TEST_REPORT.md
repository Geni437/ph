# Phase 8 — Test Report (Prayer Wall)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–7.

## Automated tests

```
flutter test
...
All tests passed!
```
**249/249 passing** (up from Phase 7's 224 — 25 new tests this phase, no regressions).

**New this phase:**
- `prayer_wall_repository_impl_test.dart` — null-datasource branch across all five repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful post row → domain-entity mapping including the embedded `prayer_wall_reactions(count)` aggregate (confirmed the datasource's one-element-array response shape, `[{"count": N}]`, is unwrapped correctly) and the joined-profile → `posterName` mapping; an anonymous row's null joined profile mapping to a null `posterName` rather than throwing; `getMyReaction` mapping a null row to `false`.
- `wall_posts_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `submit_wall_post_view_model_test.dart` — `submit()`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions, confirming an anonymous submission's `isAnonymous: true` reaches the repository and that success updates `wallPostsProvider`.
- `reaction_view_model_test.dart` — `react()` success updates both `wallPostsProvider` (the count) and `myReactionProvider(postId)` (the reacted state) — proving the dual-invalidation wiring, not just that the call resolved.
- `wall_post_moderation_view_model_test.dart` — `delete()` re-fetches `wallPostsProvider` on success, mirrors `MembershipDecisionViewModel.remove()`'s test shape.
- `prayer_wall_post_form_test.dart` — validation on an empty message; toggling anonymous and submitting sends `isAnonymous: true` through and invokes the `onSubmitted` callback the screen uses to pop back to the feed.
- `prayer_wall_post_tile_test.dart` — shows "Anonymous" vs. a real poster name; shows the praying count; tapping the reaction button reacts and then disables the button (`onPressed` becomes `null`); a non-admin sees no delete button at all; an admin sees one that opens a confirm dialog, and only the dialog's own "Delete" button (disambiguated from the tile's via `find.descendant(of: find.byType(AlertDialog), ...)`, the same technique `ministry_member_tile_test.dart` established in Phase 6) triggers the actual deletion.

No test-writing issues this phase (unlike Phase 6's const-fixture issue or Phase 7's `AppTheme.light`-in-`const` mistake) — every new test file compiled and passed on the first run.

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00017`/`00018` with no errors.
2. **Sample data seeded**: three `prayer_wall_posts` rows and two cross-account `prayer_wall_reactions` rows.
3. **Reaction correctness verified against the live backend with two real accounts**, extending Phase 7's live-JWT methodology to a genuinely concurrent, cross-account scenario for the first time: an account's first reaction to a seeded post (already reacted via the original seed data) correctly failed with a `23505` unique-violation on retry; a second, independent real account reacted to the same post successfully, and the embedded-count query confirmed the total went from 1 to 2; a third attempt — one account trying to insert a reaction row under a *different* account's `user_id` — was rejected outright by RLS (`42501`).
4. **Insert-side anonymity checks re-verified for `prayer_wall_posts`**, the same three cases Phase 7 established for `prayer_requests`: a non-anonymous insert impersonating another real user's `user_id` was rejected; an insert claiming `is_anonymous: true` while still carrying the caller's own `user_id` was rejected; a properly anonymous insert succeeded, and the resulting row's `user_id` was confirmed `null` by direct query.
5. **Moderation verified with a real non-admin and a real admin account**: the non-admin's attempt to delete a post it had itself just created affected zero rows (no self-delete policy exists, by design); a separate account promoted to `admin` via direct SQL successfully deleted the same post, confirmed removed by a follow-up query.
6. **The full member-facing flow was confirmed on-device**, installed via `flutter build apk --debug --dart-define-from-file=env/dev.json` and `adb install`: the dashboard grid's "Prayer Wall" tile (no longer showing "Soon") opened the feed; the feed correctly rendered named posts with a person icon and real name, the anonymous seed post with a person-off icon and "Anonymous", each post's message, date, and praying count; tapping "Post" opened the compose form, and submitting a real anonymous post (typed live on-device) correctly popped back to the feed with the new post appearing at the top showing "Anonymous" and a count of 0; tapping that post's reaction button was confirmed, via a direct database query, to have correctly recorded the signed-in account's reaction against that post.
7. **All throwaway test accounts used for the reaction/moderation checks were deleted after verification** (their reactions cascade-deleted automatically via `on delete cascade`), leaving the project's data at exactly the intentional seed content plus the two organic on-device test posts described in `DATABASE_SCHEMA.md`.

## Not covered (documented, not silently skipped)

- **The settled, post-tap visual state of the reaction button (count incremented, button showing its disabled/reacted state) was not captured in a clean screenshot.** The physical test device's screen has a very short timeout and repeatedly locked or navigated away between automated steps during this phase's on-device session. The reaction's correctness was independently confirmed via a direct database query immediately after the tap (see above) rather than a settled screenshot — the underlying behavior is proven, but the specific visual transition wasn't captured on camera, so to speak.
- The admin/moderation UI (the delete button and confirm dialog on `PrayerWallPostTile`) was not exercised on-device — no admin account was signed in on the physical device during this phase. Its correctness is proven via passing widget tests and direct live-backend verification (see above).
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
