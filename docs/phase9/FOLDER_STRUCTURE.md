# Phase 9 — Folder Structure

Only new/changed paths shown — everything from Phases 1–8 is unchanged except `app_router.dart`/`app_routes.dart` and one `church_hub` widget.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /growth-tracker
│   └── app_routes.dart                          # + growthTracker
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Growth Tracker" tile, the grid's 6th
│   └── growth_tracker/                          # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── growth_habit.dart
│       │   │   ├── habit_log_date.dart
│       │   │   └── habit_progress.dart
│       │   ├── repositories/growth_tracker_repository.dart
│       │   └── utils/calculate_streak.dart      # pure function, no Riverpod/Supabase deps
│       ├── data/
│       │   ├── datasources/growth_tracker_remote_datasource.dart
│       │   └── repositories/growth_tracker_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── growth_habits_provider.dart
│           │   ├── my_habit_log_dates_provider.dart
│           │   ├── habit_progress_provider.dart         # pure derived provider
│           │   └── check_in_view_model.dart             # family, by habitId
│           ├── widgets/habit_tile.dart
│           └── screens/growth_tracker_screen.dart       # the only screen this phase needs

supabase/migrations/
├── 00001–00018                                   # unchanged (Phases 1–8)
├── 00019_create_growth_tracker_tables.sql        # NEW
└── 00020_growth_tracker_rls_policies.sql         # NEW — growth_habit_logs gets no
                                                   # admin_all policy, a first for this codebase

test/features/growth_tracker/                     # NEW — mirrors lib/features/growth_tracker
├── fakes/fake_growth_tracker_repository.dart
├── domain/utils/calculate_streak_test.dart        # pure unit tests, no scaffolding
├── data/repositories/growth_tracker_repository_impl_test.dart
└── presentation/
    ├── providers/ (habit_progress, check_in_view_model)
    └── widgets/habit_tile_test.dart

docs/phase9/                                      # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
