# Phase 5 — Test Report (Events)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–4.

## Automated tests

```
flutter test
...
All tests passed!
```
**156/156 passing** (up from Phase 4's 131 — 25 new tests this phase, no regressions).

**New this phase:**
- `events_repository_impl_test.dart` — null-datasource branch across all six methods; a mocked `PostgrestException` → `ServerFailure` proof; a successful event-row → domain-entity mapping (including the `event_categories(name)` join); `getMyRsvp` mapping a null row to a null `EventRsvp` (no response yet, not an error); `getMyUpcomingEvents` proven to filter out both a null-joined row and a row whose event is already in the past — exercising the client-side date filter described in `ARCHITECTURE_SUMMARY.md`.
- `event_categories_provider_test.dart` — the same `AsyncData`/`AsyncError` shape as every other fetch-provider test in this codebase.
- `events_filter_provider_test.dart` — `filteredEventsProvider`'s pure filtering logic: no filter passes everything through; category filter narrows correctly; search matches title or location case-insensitively.
- `rsvp_view_model_test.dart` — `setRsvp`'s `AsyncLoading` → `AsyncData`/`AsyncError` transitions against a hand-written `FakeEventsRepository`, **and** confirms the success path actually updates `myRsvpProvider(eventId)`'s value (not just that the notifier's own state resolved) — proving the invalidation wiring works, not just the call.
- `event_card_test.dart`, `event_category_chips_test.dart` — rendering and selection, same shape as `live_church`'s equivalents.
- `rsvp_button_test.dart` — no guest stepper before any RSVP; tapping "Going" saves and reveals the stepper; tapping `+` increases the guest count; tapping "Not Going" hides the stepper again.

One test-writing bug caught and fixed during this phase, not a product bug: an `rsvp_view_model_test.dart` test read provider state without ever pumping a widget tree, hitting the same Riverpod autodispose-timer/pending-timer issue first documented in Phase 2's `BUGS_FIXED.md` — fixed by pumping a trivial widget tree and disposing the container explicitly inside the test body, the established recipe.

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00011`/`00012` with no errors.
2. **Sample data seeded**: four `event_categories` rows; the existing "Community Potluck" event given a description and category; a second event, "Youth Night: Game On," inserted with its own category and description.
3. **Rebuilt and installed on the connected physical Android device** with `--dart-define-from-file=env/dev.json`.
4. **Full browse/filter/RSVP flow confirmed on-device**: opened Events from both the nav grid tile and the quick action, browsed the list, used the search box and category chips, opened an event's detail screen, and RSVP'd "Going" with a guest count. Confirmed directly in the database that the resulting `event_rsvps` row had the correct `status` and `guest_count`.
5. **"My Events" confirmed showing both RSVP'd events.**
6. **The upsert-not-duplicate guarantee was specifically chased down, not just assumed.** An initial verification pass reported the "Not Going" toggle working, but a direct database check showed both RSVPs still `going` — the discrepancy was investigated rather than accepted, and a second, deliberate retry confirmed the real behavior: the same `event_rsvps` row for that event updated to `status: 'not_going'` with a fresh `updated_at`, and the table's total row count stayed at two (one per event), not three. This is exactly the behavior `ARCHITECTURE_SUMMARY.md` calls out as load-bearing for this phase.

## Not covered (documented, not silently skipped)

- No second real user account was used to confirm one member truly cannot read or modify another member's RSVP — the `auth.uid() = user_id` policy is structurally identical to patterns already relied on elsewhere, but hasn't been independently exercised this phase.
- Category admin-write (`event_categories_admin_all`) was exercised only via the Management-API-SQL sample-data inserts, not through an in-app admin flow (none exists yet — see `KNOWN_ISSUES.md`).
- iOS was not verified live, same Windows-only environment constraint as every phase so far.
