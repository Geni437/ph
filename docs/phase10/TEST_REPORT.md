# Phase 10 — Test Report (Dream Journal)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–9.

## Automated tests

```
flutter test
...
All tests passed!
```
**302/302 passing** (up from Phase 9's 271 — 31 new tests this phase, no regressions).

**New this phase:**
- `dream_journal_repository_impl_test.dart` — null-datasource branch across all six repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful entry row → `DreamEntry` mapping (including the `dream_tags(name)` join and mood parsing); a shared review row → `AdminDreamEntry` mapping (including the disambiguated `profiles!user_id(display_name)` join); `createEntry` proven to send the mood's raw string value to the datasource.
- `my_dream_entries_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `dream_entry_form_view_model_test.dart` — `save()` with no `id` calls `createEntry` (not `updateEntry`) and re-fetches `myDreamEntriesProvider`; `save()` with an `id` calls `updateEntry` (not `createEntry`) — this is the first test in this codebase proving a view model correctly branches between two repository methods based on an argument, rather than always calling the same one; failure surfaces as a `ServerFailure`.
- `delete_entry_view_model_test.dart` — `delete()`'s `AsyncLoading` → `AsyncData` transition and re-fetch of `myDreamEntriesProvider`.
- `interpretation_reply_view_model_test.dart` — `submitReply()` sends the correct `repliedBy` and re-fetches `sharedEntriesForReviewProvider` on success.
- `dream_entry_tile_test.dart` — renders title/mood/tag; falls back to "Untitled dream" when no title is set; invokes `onTap`.
- `dream_entry_form_test.dart` — validation on an empty description; the Delete button appears only when editing an existing entry (absent when creating); selecting a mood chip and saving calls `createEntry`; tapping Delete opens a confirm dialog, and only the dialog's own "Delete" button (disambiguated via `find.descendant(of: find.byType(AlertDialog), ...)`, the technique Phase 6 established) triggers the actual deletion.
- `admin_dream_entry_tile_test.dart` — renders the requester's name and the dream description; tapping "Send Reply" with a real reply submits it; tapping it with an empty/whitespace reply does not — the same guard Phase 7's code review added to `AdminPrayerRequestTile`, carried forward here from the start rather than being found as a bug.

Two test-writing issues caught and fixed during this phase, not product bugs:
1. `dream_entry_form_test.dart`'s buttons ("Save Entry"/"Delete Entry") sit below the default 600px test-viewport height inside a `SingleChildScrollView`, so `tester.tap()` initially failed with "derived an Offset that would not hit test on the specified widget." Fixed by calling `tester.ensureVisible(...)` before each such tap.
2. Two provider tests (`dream_entry_form_view_model_test.dart`'s update-branch test and `delete_entry_view_model_test.dart`'s first test) hit the Riverpod autodispose pending-timer issue first documented in Phase 2's `BUGS_FIXED.md` and hit again in Phase 5: one never pumped a widget tree before reading provider state; the other pumped a tree but never overrode `currentUserIdProvider`, which `myDreamEntriesProvider` needs and which errored without it, scheduling a retry timer. Fixed by applying the established recipe (pump `UncontrolledProviderScope`, listen before pumping, override every provider a listened-to provider actually depends on, dispose the container explicitly inside the test body) to both.

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00021`/`00022` with no errors.
2. **Sample data seeded**: three `dream_tags` rows.
3. **The full CRUD lifecycle was verified with a real account**: created an unshared entry and a separate shared entry; edited the unshared entry's title, description, and mood, confirming only those fields changed; deleted the unshared entry and confirmed the row was gone entirely, not status-marked.
4. **The shared-vs-unshared admin-visibility boundary — this phase's central proof — was verified in both directions with a real admin account** (promoted via direct SQL): an unfiltered query returned exactly the one shared entry, correctly joined with the requester's real display name; a direct-by-id lookup for the *unshared* entry from the same member returned an empty array, not an error; a `PATCH` reply attempt against the shared entry succeeded, while the identical attempt against the unshared entry affected zero rows.
5. **The member saw the admin's reply in their own view** — a follow-up self-select as the original account returned both entries with the reply correctly attached to the shared one and `null` on the other.
6. **Insert-side impersonation was verified blocked**: a second real account's attempt to insert an entry under the first account's `user_id` was rejected by RLS (`42501`).
7. **Non-admin reply capability was verified blocked, independent of visibility**: the second account's attempt to write `interpretation_reply` on the *first* account's shared entry — content it could theoretically see if it were an admin — affected zero rows, since it is not an admin.
8. **A second, unrelated real member's total invisibility into the first account's data was verified, alongside that same account's own normal functionality**: an unfiltered query as the second account returned nothing at all (not even the shared entry), while a legitimate self-insert of that account's own, unrelated entry succeeded normally — proving the isolation is specific to cross-account access, not a general failure.
9. **All throwaway test accounts were deleted after verification**, with the one dangling `replied_by` reference (from deleting the throwaway admin who had left the real reply) nulled out first so the live project's data is left clean, retaining only the intentional shared-with-reply demo entry.

10. **The device reconnected in a later session, confirming the create and edit flows live**: the "Dream Journal" dashboard tile opened the list screen correctly; a real entry (title, description, date picker defaulting to today, a mood chip, a tag chip, and the share toggle) was created through the actual UI and confirmed by direct database query immediately after; the list tile rendered the new entry with its title, mood/tag chips, date, and a share-indicator icon exactly as designed; tapping it opened the edit form correctly pre-filled from that entry (description, date, and the previously-selected mood chip shown as checked), confirming the `extra`-based navigation (passing the existing `DreamEntry` from the list screen rather than re-fetching by id) works correctly end-to-end.

## Not covered (documented, not silently skipped)

- **The Delete button's on-device confirm-dialog flow was not captured this session** — repeated navigation/stale-nav-stack friction on the test device interrupted the attempt before a clean screenshot of it was obtained. Deletion itself is independently and rigorously proven correct via direct database verification (see above, and Phase 9/8's identical device-friction precedent) and covered by a passing widget test; only the specific on-device tap-through of the confirm dialog is deferred, not the underlying behavior.
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
