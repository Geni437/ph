# Phase 2 — Folder Structure

Only new/changed paths shown — everything from Phase 1 (`core/`, `features/auth/`) is unchanged except `lib/core/routing/app_router.dart` (updated) and `lib/features/splash/**` (deleted).

```
lib/
├── app.dart                                    # unchanged
├── core/
│   └── routing/
│       ├── app_router.dart                     # `/` now builds HomeDashboardScreen, not SplashScreen
│       └── app_routes.dart                      # `splash` route constant renamed to `home`
└── features/
    ├── auth/                                    # unchanged (Phase 1)
    ├── profile/                                 # NEW — small, feeds the greeting header
    │   ├── domain/
    │   │   ├── entities/profile.dart             # Profile, UserRole
    │   │   └── repositories/profile_repository.dart
    │   ├── data/
    │   │   ├── datasources/profile_remote_datasource.dart
    │   │   └── repositories/profile_repository_impl.dart   # + colocated provider
    │   └── presentation/
    │       └── providers/current_profile_provider.dart
    └── church_hub/                              # NEW — the dashboard
        ├── domain/
        │   ├── entities/
        │   │   ├── daily_content.dart            # DailyContent, DailyContentKind
        │   │   ├── announcement.dart
        │   │   ├── service_time.dart
        │   │   ├── event_summary.dart
        │   │   ├── featured_sermon.dart
        │   │   ├── prayer_focus.dart
        │   │   └── live_stream_status.dart
        │   └── repositories/church_hub_repository.dart
        ├── data/
        │   ├── datasources/church_hub_remote_datasource.dart
        │   └── repositories/church_hub_repository_impl.dart   # + colocated provider
        └── presentation/
            ├── providers/                        # one @riverpod Future<T> per section
            │   ├── daily_verse_provider.dart
            │   ├── daily_declaration_provider.dart
            │   ├── announcements_provider.dart
            │   ├── service_times_provider.dart
            │   ├── upcoming_events_provider.dart
            │   ├── featured_sermon_provider.dart
            │   ├── prayer_focus_provider.dart
            │   └── live_stream_status_provider.dart
            ├── widgets/
            │   ├── dashboard_async_section.dart   # shared loading/error treatment
            │   ├── dashboard_tile.dart             # shared tile shape (quick actions + nav grid)
            │   ├── greeting_header.dart
            │   ├── daily_content_cards.dart        # DailyVerseCard + DailyDeclarationCard
            │   ├── announcements_section.dart
            │   ├── service_times_card.dart
            │   ├── mini_calendar_strip.dart
            │   ├── upcoming_events_section.dart
            │   ├── featured_sermon_card.dart
            │   ├── prayer_focus_card.dart
            │   ├── live_stream_banner.dart
            │   ├── quick_actions_row.dart
            │   └── navigation_cards_grid.dart
            └── screens/home_dashboard_screen.dart  # the new `/` route

supabase/migrations/
├── 00001–00004                                   # unchanged (Phase 1)
├── 00005_create_church_hub_tables.sql             # NEW
└── 00006_church_hub_rls_policies.sql              # NEW

test/
├── support/settled.dart                          # NEW — shared test helper (see TEST_REPORT.md)
├── features/church_hub/                          # NEW — mirrors lib/features/church_hub
├── features/profile/                              # NEW — mirrors lib/features/profile
└── features/splash/                               # DELETED (feature removed)

docs/phase2/                                       # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
