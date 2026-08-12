# Phase 2 — Architecture Summary (Church Hub)

## Scope

The first content phase: a real, Supabase-backed home dashboard ("Church Hub") that replaces Phase 1's placeholder `SplashScreen` as the screen a signed-in member lands on. Covers: Home Dashboard, Daily Verse, Daily Prophetic Declaration, Announcements, Upcoming Events (+ mini calendar), Featured Sermon, Service Times, Navigation Cards, Prayer Focus, Quick Actions, Live Stream Banner, Greeting Header, and a responsive (phone/tablet) layout.

Four scope decisions confirmed with the client before implementation:
- No admin/CMS UI this phase — content is modeled as Supabase tables with RLS, populated via Supabase Studio (or, as it turned out, via direct REST inserts during this session's live verification — see `KNOWN_ISSUES.md`).
- Cards pointing at features that don't exist yet (Featured Sermon → Phase 3, Events → Phase 5, Giving → Phase 4, etc.) render real data but have no tap action until their destination is actually built.
- Live Stream Banner is status-only (`is_live` flag) — no video provider integrated yet.
- The dashboard is the new `/` route, replacing `SplashScreen` outright (which is deleted).

## Two new features, one small and one the main event

**`lib/features/profile/`** — small, exists only to fetch the signed-in user's `profiles` row (needed for the greeting header's display name). Same Clean Architecture shape as every other feature: `Profile` entity, `ProfileRepository` interface, `ProfileRepositoryImpl` (null-datasource-safe like `AuthRepositoryImpl`), `currentProfileProvider`.

**`lib/features/church_hub/`** — the dashboard itself:
- **Domain**: one Freezed entity per dashboard concept (`DailyContent`, `Announcement`, `ServiceTime`, `EventSummary`, `FeaturedSermon`, `PrayerFocus`, `LiveStreamStatus`) and a single `ChurchHubRepository` interface with one read method per concept. One repository rather than seven, since every method is "read one Supabase table" — there's no independent business logic per concept that would justify separate repositories.
- **Data**: `ChurchHubRemoteDataSource` (one thin wrapper, one query method per table) and `ChurchHubRepositoryImpl` (catches exceptions, maps via the existing `ExceptionMapper`, returns `Result<T>`; null-datasource-safe).
- **Presentation**: eight independent `@riverpod Future<T>` providers, one per dashboard section, so a slow or failing section never blocks the rest of the dashboard. Each provider unwraps its `Result<T>` by throwing the `Failure` on failure (`result.fold((f) => throw f, (d) => d)`), surfacing it through the provider's own `AsyncValue.error` rather than double-wrapping — every card can just use the shared `DashboardAsyncSection` widget's `.hasValue`/`.hasError` handling directly.

## Design patterns worth calling out

- **`DashboardAsyncSection<T>`** — one shared loading/error treatment for all eight sections, instead of each card reimplementing it. Shows the *last-known value* while a refresh is in flight rather than blanking to a spinner (pull-to-refresh already gives a global loading affordance; a flaky connection shouldn't blank a card that already loaded once) — this is the phase's whole "offline caching" story, deliberately scoped to graceful degradation rather than a local database (same line Phase 1 drew for the connectivity banner).
- **`DashboardTile`** — one shared tile shape for both `QuickActionsRow` and `NavigationCardsGrid`. A tile with no `onTap` renders visibly inert (dimmed, no ripple, a "Soon" chip) rather than pretending a destination exists.
- **`MiniCalendarStrip`** — a custom horizontal date-strip rather than a calendar-grid package dependency, since a 14-day strip with event dots is all this phase needs and it fits the design system better than a generic widget would.
- **Session-gating stays in the router, not the screen.** `HomeDashboardScreen` itself checks `authStateChangesProvider` once (to show a brief loading state during cold-start session restore) but otherwise doesn't duplicate the auth-gating logic already living in `appRouter`'s `redirect` — it trusts the router to only ever route it to an authenticated user.
- **`SplashScreen` retired entirely** (`lib/features/splash/**` deleted, including its tests) — it was explicitly documented in Phase 1 as temporary scaffolding, and this is the phase that supersedes it.

## New Supabase schema

Seven new tables (`daily_content`, `announcements`, `service_times`, `prayer_focus`, `live_stream_status`, plus lightweight `events` and `sermons` previews for Phases 5 and 3 to later extend), all authenticated-read / admin-write via the same `is_admin()` helper and `set_updated_at()` trigger function Phase 1 already established. See `DATABASE_SCHEMA.md`.

## What's different about this phase's verification

Unlike Phase 1 (which never touched a live backend), this phase **was verified against a real, newly-provisioned Supabase project**: migrations applied via the Supabase CLI, a real account registered through the app's own Register screen, the `handle_new_user()` trigger confirmed to have actually fired (a risk carried since Phase 1), and the dashboard confirmed rendering real seeded content on the physical device. See `TEST_REPORT.md` for the full account.
