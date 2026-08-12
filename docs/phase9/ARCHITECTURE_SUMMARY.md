# Phase 9 — Architecture Summary (Spiritual Growth Tracker)

## Scope

A personal habit tracker: a member checks off a small, admin-managed set of spiritual disciplines (Bible Reading, Prayer, Serving Others) each day and sees a running streak per habit. No detailed spec for this phase survived from the original brief (confirmed by a repo/docs search — the same situation every phase since Phase 4 has been in). Scope was confirmed directly with the client via clarifying questions before implementation:
- **Core concept**: a checklist with daily check-off + streak, not a free-form journal — deliberately distinct from the journal-style features coming in Phase 10 (Dream Journal) and Phase 11 (Testimony Tracker).
- **Habit list**: admin-managed and shared across all members, the same catalog shape `ministry_categories`/`event_categories` already established.
- **Visibility**: strictly private to the member — no leader or admin visibility at all.

This is the sixth and, for now, final tile in `NavigationCardsGrid` (Sermons, Events, Ministries, Prayer Requests, Prayer Wall, Growth Tracker).

## The first table in this codebase with no `admin_all` policy

Every table introduced in Phases 1–8 carries a blanket `admin_all` policy (`using (is_admin(auth.uid()))`) for support/consistency, even tables holding fairly personal data (`prayer_requests`, `prayer_wall_posts`). This phase's clarifying answer was explicit and different: "no leader or admin visibility." `growth_habit_logs` therefore gets **only** `growth_habit_logs_owner_all` (`auth.uid() = user_id`, for all commands) — no admin bypass exists at all. This was verified live, not just asserted from reading the policy: a real account promoted to `admin` queried another user's logs directly by `user_id` filter and got back an empty array, proving the absence of a policy actually holds rather than merely being untested. `growth_habits` — the shared, non-personal catalog — keeps the familiar authenticated-read/admin-write shape; only the personal log table is the departure.

## Two decisions made without a client question (UX-level, not scope-level)

1. **Checking in is a toggle, not permanent.** Prayer Wall's reactions (Phase 8) were deliberately one-directional per that phase's clarifying answer; a habit checkbox is a different kind of interaction — a person taps it by mistake far more plausibly than a "praying" reaction, so `setCheckedIn` supports un-checking today's entry by deleting the row. Verified live: unchecking a habit removed the underlying row entirely, matching the UI exactly, not merely flipping a status.
2. **Only a current streak is shown, not a history/calendar view or a longest-streak record.** Keeps this phase's scope to exactly what was asked for. A richer history view is flagged in `REMAINING_RISKS.md` as a plausible near-term ask, not built speculatively.

## `calculateStreak`: a pure function, tested in isolation

Unlike every prior phase's business logic (which lived inside a repository or a derived provider), the streak calculation is a standalone function in `domain/utils/calculate_streak.dart` taking a `Set<DateTime>` and "today," with no Riverpod or Supabase dependency at all. This let its seven edge cases (empty set, consecutive days, a gap breaking the streak, the "grace period" where not-yet-checking-in-today doesn't break yesterday's streak, and date values with non-midnight time components) be unit-tested directly and immediately, before any provider or widget code existed — the fastest feedback loop of any piece of logic in this codebase to date.

## New Flutter feature: `lib/features/growth_tracker/`

- **Domain**: `GrowthHabit` (id, name, description?). `HabitLogDate` (habitId, date) — deliberately narrow, since `calculateStreak` only ever needs bare dates. `HabitProgress` (habit, isCheckedToday, currentStreak) — built client-side from `growthHabitsProvider` + `myHabitLogDatesProvider` via `calculateStreak`, the same "derive from already-fetched lists" shape `filteredMinistriesProvider` uses rather than a bespoke joined query. `GrowthTrackerRepository`: `getHabits()`, `getMyLogDates(userId)` (every log across all habits in one fetch, avoiding one query per habit), `setCheckedIn(...)` (insert-or-delete toggle).
- **Data**: `GrowthTrackerRemoteDataSource` + `GrowthTrackerRepositoryImpl`. `log_date` is stored as a bare Postgres `date`, not a `timestamptz` — the datasource hand-formats it as `YYYY-MM-DD` (matching `formatShortDate`'s "no `intl`" convention) since PostgREST expects that exact shape for a `date` column.
- **Presentation**: `growthHabitsProvider`, `myHabitLogDatesProvider` (plain fetches), `habitProgressProvider` (pure derived provider), `CheckInViewModel(habitId)` (family; invalidates `myHabitLogDatesProvider` on success, which cascades to `habitProgressProvider` automatically since it's derived).
- **Widgets**: `HabitTile` — a `CheckboxListTile` (not a bare `Checkbox` + separate `Text`) so the habit name, streak text, and checkbox state are all read together by a screen reader, the same reasoning `SwitchListTile` was chosen over a bare `Switch` in Phase 7.
- **Screens**: `GrowthTrackerScreen` — a single list of `HabitTile`s, with no separate compose/submit screen. This is the first phase where a member isn't creating any content at all, just checking off an existing catalog — the simplest screen shape in this codebase to date.
- **Routing**: `AppRoutes.growthTracker = '/growth-tracker'` — one route, no sub-routes (no "my"/"review" concept applies to a page that's already entirely private and single-view).

## What's different about this phase's verification

Building on the reaction-uniqueness verification Phase 8 introduced, this phase's live check extended to a **three-way privacy proof** rather than a two-way one: a real account's own logs were confirmed visible only to itself, invisible to a second real account with no special relationship to it, and — the novel part — invisible even to a real account promoted to `admin`. No prior phase's private data (not `prayer_requests`, not `prayer_wall_posts`) has ever had its admin-inaccessibility specifically proven live; every one of them intentionally kept an `admin_all` escape hatch. This phase is the first to remove that hatch and then prove, against the real backend, that removing it actually worked.
