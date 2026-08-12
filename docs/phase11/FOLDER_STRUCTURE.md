# Phase 11 — Folder Structure

Only new/changed paths shown — everything from Phases 1–10 is unchanged except `app_router.dart`/`app_routes.dart`, one `church_hub` widget, and (retroactively) Phase 8's `profiles` visibility.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /testimonies, /testimonies/my,
│   │                                             #   /testimonies/new, /testimonies/review,
│   │                                             #   /testimonies/:testimonyId
│   └── app_routes.dart                          # + testimonies, myTestimonies, newTestimony,
│                                                 #   testimonyReview, testimony(id)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Testimonies" tile, the grid's 8th
│   └── testimony_tracker/                       # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── testimony.dart                # member's own full view
│       │   │   └── community_testimony.dart      # shared by public feed + admin review
│       │   └── repositories/testimony_tracker_repository.dart
│       ├── data/
│       │   ├── datasources/testimony_tracker_remote_datasource.dart
│       │   └── repositories/testimony_tracker_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── my_testimonies_provider.dart
│           │   ├── public_testimonies_provider.dart
│           │   ├── testimonies_for_review_provider.dart
│           │   ├── testimony_form_view_model.dart        # one-shot, backs create + edit
│           │   ├── delete_testimony_view_model.dart      # family — dual-purpose, self or admin
│           │   └── approve_testimony_view_model.dart     # family, admin-only in practice
│           ├── widgets/
│           │   ├── testimony_tile.dart
│           │   ├── community_testimony_tile.dart
│           │   ├── testimony_form.dart
│           │   └── admin_testimony_tile.dart
│           └── screens/
│               ├── public_testimonies_screen.dart         # the dashboard tile's destination
│               ├── my_testimonies_screen.dart
│               ├── testimony_form_screen.dart              # create/edit, existingTestimony via `extra`
│               └── testimony_review_screen.dart

supabase/migrations/
├── 00001–00022                                              # unchanged (Phases 1–10)
├── 00023_fix_prayer_wall_profile_visibility.sql             # NEW — retroactive Phase 8 fix
├── 00024_create_testimony_tracker_tables.sql                # NEW
└── 00025_testimony_tracker_rls_policies.sql                 # NEW — the first true three-tier
                                                               # visibility model in this codebase

test/features/testimony_tracker/                              # NEW — mirrors lib/features/testimony_tracker
├── fakes/fake_testimony_tracker_repository.dart
├── data/repositories/testimony_tracker_repository_impl_test.dart
└── presentation/
    ├── providers/ (my_testimonies, public_testimonies, testimonies_for_review,
    │               testimony_form_view_model, delete_testimony_view_model,
    │               approve_testimony_view_model)
    └── widgets/ (testimony_tile, community_testimony_tile, testimony_form, admin_testimony_tile)

docs/phase8/                                                   # UPDATED, not new
├── KNOWN_ISSUES.md, BUGS_FIXED.md                             # cross-referenced entries for the
                                                                 # migration 00023 retrofit

docs/phase11/                                                  # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
