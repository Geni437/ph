# Phase 7 — Folder Structure

Only new/changed paths shown — everything from Phases 1–6 is unchanged except `app_router.dart`/`app_routes.dart`, one `church_hub` widget, and `core/widgets/premium_text_field.dart` (one new optional parameter).

```
lib/
├── core/
│   ├── routing/
│   │   ├── app_router.dart                      # + /prayer-requests, /prayer-requests/my,
│   │   │                                         #   /prayer-requests/review
│   │   └── app_routes.dart                       # + prayerRequests, myPrayerRequests,
│   │                                              #   prayerRequestsReview
│   ├── utils/
│   │   └── date_formatting.dart                  # NEW — formatShortDate, promoted rather than
│   │                                              #   duplicated a third time
│   └── widgets/
│       └── premium_text_field.dart               # + optional `maxLines` param (default 1)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart            # "Prayer Requests" tile wired to /prayer-requests
│   └── prayer_requests/                          # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── prayer_request_status.dart    # PrayerRequestStatus enum
│       │   │   ├── prayer_request.dart           # member's own view
│       │   │   └── admin_prayer_request.dart     # admin/leader-facing view
│       │   └── repositories/prayer_requests_repository.dart
│       ├── data/
│       │   ├── datasources/prayer_requests_remote_datasource.dart
│       │   └── repositories/prayer_requests_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── my_prayer_requests_provider.dart
│           │   ├── prayer_requests_for_review_provider.dart      # leader-or-admin, RLS-scoped
│           │   ├── submit_prayer_request_view_model.dart         # one-shot, not family-keyed
│           │   ├── prayer_request_decision_view_model.dart        # family, by request id
│           │   └── is_any_ministry_leader_provider.dart           # nav-gate only, not RLS
│           ├── widgets/
│           │   ├── prayer_request_form.dart
│           │   ├── prayer_request_tile.dart
│           │   └── admin_prayer_request_tile.dart
│           └── screens/
│               ├── submit_prayer_request_screen.dart
│               ├── my_prayer_requests_screen.dart
│               └── prayer_requests_review_screen.dart

supabase/migrations/
├── 00001–00014                                    # unchanged (Phases 1–6)
├── 00015_create_prayer_requests_table.sql         # NEW
└── 00016_prayer_requests_rls_policies.sql         # NEW — includes 1 additive `profiles` policy

test/features/prayer_requests/                     # NEW — mirrors lib/features/prayer_requests
├── fakes/fake_prayer_requests_repository.dart
├── data/repositories/prayer_requests_repository_impl_test.dart
└── presentation/
    ├── providers/ (my_prayer_requests, submit_prayer_request_view_model,
    │               prayer_request_decision_view_model)
    └── widgets/ (prayer_request_form, prayer_request_tile, admin_prayer_request_tile)

docs/phase7/                                       # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
