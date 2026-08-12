# Phase 2 — Test Report (Church Hub)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phase 1 — no new rule exceptions were needed.

## Automated tests

```
flutter test
...
All tests passed!
```
**68/68 passing** (up from Phase 1's 41 — 27 new tests this phase, no regressions).

**New this phase:**
- `church_hub_repository_impl_test.dart` — all 8 read methods return `Failure.network` when unconfigured (null datasource, never throws); a `mocktail`-mocked datasource proves `PostgrestException` → `ServerFailure` mapping and a successful-row → domain-entity mapping.
- `profile_repository_impl_test.dart` — same null-datasource contract, plus a successful row → `Profile` mapping (including `role` parsing).
- `daily_verse_provider_test.dart`, `announcements_provider_test.dart`, `live_stream_status_provider_test.dart` — representative section providers (the shape repeats identically across all 8, so these three plus the full repository coverage above is the right amount of testing, not eight near-identical suites) — `AsyncLoading` → `AsyncData`/`AsyncError` transitions via a hand-written `FakeChurchHubRepository`.
- `greeting_header_test.dart` — shows the name once the profile loads; falls back to just the time-of-day greeting (no name, no comma) while loading.
- `announcements_section_test.dart` — renders real data once loaded; shows a retry affordance on failure.
- `mini_calendar_strip_test.dart` — renders all 14 day cells; shows an event dot only on a day with a matching event, and no dot when there are none.
- `home_dashboard_screen_test.dart` — shows a loading spinner before auth status resolves; renders the full dashboard (including the greeting name and seeded announcement) once authenticated; pull-to-refresh doesn't throw.
- `home_dashboard_responsive_test.dart` — pumps the dashboard at a phone width (390px) and a tablet width (1024px) and asserts the daily-content cards actually move from stacked (no `Row` ancestor) to side-by-side (`Row` ancestor present) — a real assertion on the responsive behavior, not just "it builds."
- `app_router_test.dart` — updated for `HomeDashboardScreen` replacing `SplashScreen` at `/`.

## A genuinely tricky testing problem this phase surfaced (and fixed)

Riverpod's autodispose `FutureProvider`s schedule a retry `Timer` after an error (an automatic resilience feature), and `pumpAndSettle()` only waits for scheduled *frames*, not arbitrary timers — so a bare `ProviderContainer` test that reaches an error state can leave a "pending timer" that fails `flutter_test`'s end-of-test invariant check, or in a plain (non-widget) `test()`, can hang for the full 30-second timeout waiting on a Future that Riverpod's scheduler never gets a chance to settle without a real Flutter binding. Both `app_router_test.dart` and the three provider tests above hit this. Fixed by: converting to `testWidgets` (which provides that binding), pumping a trivial widget tree to let the provider actually settle, and disposing the `ProviderContainer` explicitly *inside* the test body (not via `addTearDown`) so any pending retry timer is cancelled before the test ends. Factored into a shared `test/support/settled.dart` helper rather than duplicated three times. Full account in `BUGS_FIXED.md`.

## Manual / live-backend verification — the significant milestone this phase

Unlike Phase 1, this phase was verified against a **real, newly-created Supabase project**, not just structurally:

1. **Migrations applied for real.** Linked the Supabase CLI to the live project (via a personal access token, used transiently and never stored) and ran `supabase db push` — all 6 migrations (Phase 1's 4 plus this phase's 2) applied successfully with no errors.
2. **Schema verified by direct read** — confirmed the seeded `live_stream_status` row exists via a REST query.
3. **Real registration, for real.** Registered an account through the app's own `RegisterScreen` on the connected physical Android device (Samsung Galaxy Note 20). First attempt hit Supabase's default email-rate-limit (expected for a brand-new project on the shared mailer) — the app's error banner correctly surfaced the real `AuthException` message, proving the error-handling pipeline works end-to-end against a live backend, not just against fakes.
4. **`handle_new_user()` trigger confirmed firing** — after disabling email confirmation (a deliberate, client-approved dev-time setting change) and re-registering, a direct read of the `profiles` table showed a row was auto-created with the correct `display_name` and the default `member` role. This resolves a risk explicitly carried since Phase 1 ("this trigger has never fired against real Postgres").
5. **Dashboard confirmed rendering live data** — 8 sample rows were seeded across the new tables (via REST, using the service_role key transiently), and the user confirmed on-device that the dashboard renders them (greeting with real name, seeded verse/announcement/service times/etc.).

## Not covered (documented, not silently skipped)

- Automated widget tests still run against fakes, not the live project — this is normal/correct test isolation, not a gap, but worth stating explicitly since this phase *also* did live manual verification (unusual for this project so far).
- iOS was not verified live this phase either (same Windows-only environment constraint as Phase 1).
- The sample content inserted for verification is not real church content — see `KNOWN_ISSUES.md`.
