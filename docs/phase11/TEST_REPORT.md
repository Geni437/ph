# Phase 11 — Test Report (Testimony Tracker + a Phase 8 fix)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–10.

## Automated tests

```
flutter test
...
All tests passed!
```
**345/345 passing** (up from Phase 10's 302 — 43 new tests this phase, no regressions).

**New this phase:**
- `testimony_tracker_repository_impl_test.dart` — null-datasource branch across all seven repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful own-testimony row → `Testimony` mapping; a community row (with the `profiles(display_name)` join) → `CommunityTestimony` mapping; a fallback to `"Member"` when the join is null; `createTestimony` proven to send the given `userId` to the datasource.
- `my_testimonies_provider_test.dart`, `public_testimonies_provider_test.dart`, `testimonies_for_review_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `testimony_form_view_model_test.dart` — `save()` with no `id` calls `createTestimony` (not `updateTestimony`) and re-fetches `myTestimoniesProvider`; `save()` with an `id` calls `updateTestimony` (not `createTestimony`); failure surfaces as a `ServerFailure` — mirrors Phase 10's `dream_entry_form_view_model_test.dart`.
- `delete_testimony_view_model_test.dart` — `delete()`'s `AsyncLoading` → `AsyncData` transition and re-fetch of `myTestimoniesProvider`.
- `approve_testimony_view_model_test.dart` — `approve()`'s `AsyncLoading` → `AsyncData` transition, sends the correct id, and re-fetches `testimoniesForReviewProvider`.
- `testimony_tile_test.dart` — renders the title and the correct status label for each of the three states (Private / Pending Review / Public); falls back to "Untitled testimony" when there is no title; invokes `onTap`.
- `community_testimony_tile_test.dart` — renders poster name, title, and description; omits the title row when there is none.
- `testimony_form_test.dart` — validation on an empty description; the "Share publicly" toggle defaults on for a new testimony; the Delete button appears only when editing an existing testimony; entering a description and saving calls `createTestimony`; tapping Delete opens a confirm dialog, and only the dialog's own "Delete" button (disambiguated via `find.descendant`, the technique Phase 6 established) triggers the actual deletion.
- `admin_testimony_tile_test.dart` — renders the poster name and description; shows Approve + Reject for a pending testimony, Remove (no Approve) for an already-approved one; tapping Approve calls the repository with the correct id; tapping Reject opens a confirm dialog, and only the dialog's own confirm button triggers the actual deletion.

No test-writing issues (Riverpod pending-timer bug, viewport-hidden-button taps) were hit this phase — the established recipes from Phases 2/5/10 were applied proactively from the start.

## Code review fixes applied before this test run

1. **`AdminTestimonyTile`'s action row used a rigid `Row` with `mainAxisAlignment.end`** for a status `Chip` plus a `TextButton` plus (conditionally) a `PremiumButton` — on a narrow phone width, three variable-width elements in one non-wrapping row risked a `RenderFlex` overflow. Fixed by switching to a `Wrap` (`alignment: WrapAlignment.end`, with `spacing`/`runSpacing`), so the actions wrap onto a second line on narrow screens instead of overflowing. Caught during the mandatory responsiveness review, not by a failing test — `flutter test`'s default viewport happened to be wide enough not to reproduce it.
2. **`TestimonyTrackerRemoteDataSource.getPublicTestimonyRows()` and `getReviewTestimonyRows()` had identical bodies** — genuine duplication, not just similar-looking code (unlike Dream Journal's `getMyEntryRows`/`getSharedEntryRows`, which differ by a `.eq('user_id', ...)` filter). Collapsed both into one private `_getVisibleCommunityTestimonyRows()` helper; the two public, semantically-named methods now just delegate to it — RLS alone, not the query text, is what actually differentiates what each caller gets back.

Both fixes were verified with `flutter analyze` (clean) and a full `flutter test test/features/testimony_tracker` re-run (43/43 passing) before proceeding.

## Manual / live-backend verification

Two independent passes: first the Phase 8 retrofit in isolation, then the full Testimony Tracker lifecycle, both via direct `curl` calls against the live PostgREST API with real JWTs from throwaway accounts (the established methodology since Phase 6), cleaned up afterward.

1. **Migrations applied for real** via the Management API SQL endpoint (`supabase db push` could not authenticate against the pooler in this environment — see `DATABASE_SCHEMA.md`), each recorded into `supabase_migrations.schema_migrations` to keep the CLI's bookkeeping consistent with prior phases.
2. **The Phase 8 fix was verified live, first and in isolation**: a fresh, non-admin, non-ministry-leader throwaway account queried `prayer_wall_posts` with an embedded `profiles(display_name)` join for a real member's (Macveren's) own non-anonymous posts. Before migration `00023`, this returned `profiles: null` (reconfirmed live this phase). After it, the same query returned the real display name — proving the fix without needing to touch the app UI at all.
3. **A new testimony always lands unapproved**, confirmed by the author's own self-select immediately after insert (`is_approved: false`), matching the design even though the insert payload never included that field at all.
4. **A pending public testimony is invisible to an unrelated, non-admin viewer**'s feed query (`[]`), while the same testimony correctly appears in a real admin's review queue, joined with the author's real display name.
5. **A non-admin's attempt to approve someone else's testimony affects zero rows** (RLS-rejected, confirmed via `Prefer: return=representation` returning `[]`); a real admin's identical request against the same row succeeds.
6. **The viewer immediately sees the newly-approved testimony**, with the real author name.
7. **The un-approve-on-edit invariant was verified precisely, including its edge case**: the author's own `PATCH` that omitted `is_approved` from the payload was *rejected* by RLS (`42501`) rather than silently leaving the row approved — because PostgREST's partial update evaluates the `with check` against the resulting row, and an omitted column keeps its prior (still `true`) value. Retried exactly as the app's own datasource always sends the request (explicitly including `is_approved: false`), the edit succeeded, and the viewer's subsequent feed query for that id returned `[]` — confirmed disappeared.
8. **A private testimony is invisible to both an admin's review-queue list and a direct-by-id lookup** — not merely absent from a filtered list, but genuinely unreadable.
9. **Delete-path RLS was verified from both directions**: a non-owning, non-admin viewer's delete attempt on the author's private testimony affected zero rows; the author's own self-delete of that same row succeeded; separately, a real admin's moderation-delete succeeded against a still-pending public testimony (proving moderation isn't gated on approval state).
10. **All three throwaway accounts (author, promoted admin, viewer) were deleted afterward**, confirmed `remaining: 0`, leaving only the two intentional demo testimonies (one approved, one pending) in the live project.

**On-device verification** (a real connected Android device, `flutter build apk --debug --dart-define-from-file=env/dev.json`, installed and launched against the live project, logged in as the real "Macveren" account): confirmed live and captured by screenshot — the "Testimonies" dashboard tile is wired and opens the public feed directly, which correctly rendered the seeded approved testimony with Macveren's real name (proving the same author-name join the Phase 8 fix targets, working correctly here from the start since `profiles_select_by_approved_testimony` was written proactively, not retrofitted); the "My Testimonies" list (reached via the feed's person-icon app bar action) correctly showed status chips including "Pending Review"; tapping a testimony opened the edit form correctly pre-filled (title, description, the "Share publicly" toggle on); the toggle responded correctly to taps; the Delete button appeared only in edit mode; and — most importantly — saving an edit to the previously-approved seed testimony visibly reverted its status to "Pending Review" in the list, live confirmation of the same invariant proven at the API level in step 7 above.

This session hit the same device/touch friction documented in Phases 8–10's own test reports (imprecise tap-coordinate scaling, a stale go_router navigation stack occasionally re-showing a prior screen, and — new this phase — what appears to have been leftover/duplicated touch or IME events during a mid-session adb disconnect/reconnect, which left two stray test testimonies in the live database with altered content). Rather than guess at the exact mechanism, the live database was directly inspected and restored to the intended clean two-row demo state (one approved, one pending) afterward, confirmed by direct query. The backend-level verification above is unaffected by any of this, since it was performed independently via clean, deterministic `curl` calls with full control over payloads and account identity.

## Not covered (documented, not silently skipped)

- **The admin approve/reject flow (`AdminTestimonyTile`/`TestimonyReviewScreen`) was not captured on-device this phase** — proven correct via the backend `curl` sequence (steps 4–6, 9 above) and covered by passing widget/provider tests, but the actual on-device tap-through of the Approve button and the Reject confirm dialog was not attempted after the device session's touch-input friction made further exploratory taps unproductive.
- **The `Wrap`-based responsive layout fix on `AdminTestimonyTile` was not visually confirmed on a narrow physical device** — verified only by code review reasoning about available width versus content width, and by the existing widget test's default viewport (which is wide enough that the original `Row` version also would have passed).
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
