# Phase 6 — Test Report (Ministries)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–5.

## Automated tests

```
flutter test
...
All tests passed!
```
**196/196 passing** (up from Phase 5's 156 — 40 new tests this phase, no regressions).

**New this phase:**
- `ministries_repository_impl_test.dart` — null-datasource branch across all nine repository methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful ministry-row → domain-entity mapping (including both the `ministry_categories(name)` and leader-`profiles` joins); `getMyMembership` mapping a null row to a null `MinistryMembership`; `getMyMinistries` filtering out a row whose joined ministry is null; `getMinistryMembers` mapping the joined profile into `displayName`/`avatarUrl`, including the fallback `"Member"` placeholder when no profile is joined.
- `ministry_categories_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `ministries_filter_provider_test.dart` — `filteredMinistriesProvider`'s pure filtering logic: no filter passes everything through; category filter narrows correctly; search matches name or location case-insensitively.
- `membership_view_model_test.dart` — `requestToJoin()`/`leave()`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions against a hand-written `FakeMinistriesRepository`, **and** confirms the success path actually updates `myMembershipProvider(ministryId)` (to `pending` on request, to `null` on leave) and `myMinistriesProvider` (removing the ministry on leave) — not just that the notifier's own state resolved.
- `membership_decision_view_model_test.dart` — `approve()`/`decline()`/`remove()` against the fake repository, confirming each success re-fetches `ministryMembersProvider(ministryId)` (call count goes from 1 to 2) rather than just resolving its own state.
- `ministry_card_test.dart`, `ministry_category_chips_test.dart` — rendering and selection, same shape as `events`'s equivalents.
- `membership_button_test.dart` — all four visual states (no row, `pending`, `approved`, `declined`) plus the request-to-join interaction actually saving.
- `ministry_member_tile_test.dart` — a `pending` row shows Approve/Decline icon buttons and no Remove button; an `approved` row shows Remove and no Approve/Decline; tapping Approve calls the repository; tapping Remove opens a confirm dialog, and only the dialog's own "Remove" button (disambiguated from the tile's own via `find.descendant(of: find.byType(AlertDialog), ...)`) triggers the actual removal.

One test-writing issue caught and fixed during this phase, not a product bug: `fake_ministries_repository.dart` initially declared `testMinistry` as a `const` value referencing another `const` object's field (`categoryId: testMinistryCategory.id`) — Dart's compile-time constant evaluator rejected this as "not a constant expression" even though the referenced object is itself const, because Freezed-generated field access isn't guaranteed const-foldable through a full object literal the way a bare `const` variable is. Fixed by declaring `testMinistry` as `final` instead (matching `fake_events_repository.dart`'s existing precedent, where only the leaf `EventCategory` fixture is `const` and the referencing `Event` fixture is `final`).

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00013`/`00014` with no errors.
2. **Sample data seeded**: four `ministry_categories` rows; one `ministries` row ("Worship Team") with `leader_id` set to the existing seeded "Phase4 Debug" test account.
3. **Rebuilt and installed on the connected physical Android device** with `--dart-define-from-file=env/dev.json`.
4. **Member-side flow confirmed on-device**, signed in as the real account ("Macveren"): opened Ministries from the dashboard tile, saw the category chips and the seeded "Worship Team" ministry, opened its detail screen, and tapped "Request to Join." The button correctly updated to "Request Sent." Confirmed directly in the database that the resulting `ministry_members` row landed with `status = 'pending'`.
5. **Leader-side approval verified against the real backend, independent of the app UI** — this phase's core point, closing the gap every prior phase's `REMAINING_RISKS.md` had carried forward ("no second real user account has been used to independently confirm RLS isolation"):
   - Obtained a real JWT for the seeded leader account by setting a temporary known password directly via SQL (`update auth.users set encrypted_password = crypt(...)`, using Postgres's own `pgcrypto` — the same bcrypt hashing Supabase's auth server uses) and signing in through `/auth/v1/token?grant_type=password`, the same "test against the live backend with curl and a real JWT" methodology Phase 4 used for Stripe.
   - **Read**: querying `ministry_members` as the leader, filtered to their own ministry, correctly returned the pending row **with the requester's real display name joined in** (`profiles!user_id(display_name)` → `"Macveren"`) — proving both `ministry_members_leader_select` and the new `profiles_select_by_ministry_leader` policy work together correctly.
   - **Approve**: a `PATCH` as the leader (mirroring `decideMembership`) updated the row to `status: 'approved'` with `decided_by`/`decided_at` set.
   - **Remove**: a `DELETE` as the leader (mirroring `removeMember`) removed the row entirely; a follow-up `select count(*)` confirmed zero rows remained for that ministry — the row was deleted, not just marked.
6. **The negative case — a non-leader cannot read or write another ministry's rows — was independently verified, not assumed**: signed up a fresh throwaway account via `/auth/v1/signup`, obtained its JWT, and confirmed both that (a) querying `ministry_members` for the Worship Team ministry returned an **empty array**, not the approved member's row, and (b) attempting to `PATCH` that member's row to `declined` affected **zero rows** and returned no error — exactly the "RLS filters silently, it doesn't error" behavior a correctly-written policy should produce. The throwaway account was deleted afterward (`auth.users`/`profiles` rows removed) to avoid leaving test clutter in the live project.

## Not covered (documented, not silently skipped)

- The final on-device confirmation that "My Ministries" visually updates after the leader's approval, and that the detail screen's "Manage Members" button is visible only to the actual leader account signed in on-device, was interrupted mid-session by the physical device disconnecting from ADB and did not reconnect before this report was written. The underlying data/RLS behavior these screens depend on has already been independently proven correct via the direct-JWT verification above (steps 5–6), and both flows are covered by passing widget/provider tests, but the specific on-device visual confirmation for this one screen transition is deferred rather than claimed.
- Category admin-write (`ministry_categories_admin_all`) was exercised only via the Management-API-SQL sample-data inserts, not through an in-app admin flow (none exists yet — see `KNOWN_ISSUES.md`).
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
