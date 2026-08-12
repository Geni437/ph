# Phase 6 — Folder Structure

Only new/changed paths shown — everything from Phases 1–5 is unchanged except `app_router.dart`/`app_routes.dart` and one `church_hub` widget.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /ministries, /ministries/my,
│   │                                             #   /ministries/:ministryId,
│   │                                             #   /ministries/:ministryId/members
│   └── app_routes.dart                          # + ministries, myMinistries,
│                                                 #   ministryDetail(id), ministryMembers(id)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Ministries" tile wired to /ministries
│   └── ministries/                              # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── ministry.dart
│       │   │   ├── ministry_category.dart
│       │   │   ├── ministry_membership.dart     # MinistryMembership + MembershipStatus
│       │   │   └── ministry_member.dart         # leader's joined-with-profile view
│       │   └── repositories/ministries_repository.dart
│       ├── data/
│       │   ├── datasources/ministries_remote_datasource.dart
│       │   └── repositories/ministries_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── state/ministries_filter_state.dart
│           ├── providers/
│           │   ├── ministry_categories_provider.dart
│           │   ├── ministries_provider.dart
│           │   ├── ministry_detail_provider.dart        # family, by ministryId
│           │   ├── my_membership_provider.dart          # family, by ministryId
│           │   ├── my_ministries_provider.dart
│           │   ├── ministries_filter_provider.dart      # MinistriesFilter + filteredMinistriesProvider
│           │   ├── membership_view_model.dart           # family, by ministryId
│           │   ├── ministry_members_provider.dart       # family, by ministryId — leader-only in practice
│           │   └── membership_decision_view_model.dart  # family, by (ministryId, userId)
│           ├── widgets/
│           │   ├── ministry_card.dart
│           │   ├── ministry_category_chips.dart
│           │   ├── membership_button.dart
│           │   └── ministry_member_tile.dart
│           └── screens/
│               ├── ministries_screen.dart
│               ├── ministry_detail_screen.dart
│               ├── my_ministries_screen.dart
│               └── ministry_members_screen.dart

supabase/migrations/
├── 00001–00012                                  # unchanged (Phases 1–5)
├── 00013_create_ministries_tables.sql           # NEW
└── 00014_ministries_rls_policies.sql            # NEW — includes 2 additive `profiles` policies

test/features/ministries/                        # NEW — mirrors lib/features/ministries
├── fakes/fake_ministries_repository.dart
├── data/repositories/ministries_repository_impl_test.dart
└── presentation/
    ├── providers/ (ministry_categories, ministries_filter, membership_view_model,
    │               membership_decision_view_model)
    └── widgets/ (ministry_card, ministry_category_chips, membership_button,
                  ministry_member_tile)

docs/phase6/                                     # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
