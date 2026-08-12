# Phase 8 — Folder Structure

Only new/changed paths shown — everything from Phases 1–7 is unchanged except `app_router.dart`/`app_routes.dart` and one `church_hub` widget.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /prayer-wall, /prayer-wall/post
│   └── app_routes.dart                          # + prayerWall, postToWall
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Prayer Wall" tile wired to /prayer-wall
│   │                                             # (the grid's last inert placeholder)
│   └── prayer_wall/                             # NEW
│       ├── domain/
│       │   ├── entities/prayer_wall_post.dart
│       │   └── repositories/prayer_wall_repository.dart
│       ├── data/
│       │   ├── datasources/prayer_wall_remote_datasource.dart
│       │   └── repositories/prayer_wall_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── wall_posts_provider.dart
│           │   ├── my_reaction_provider.dart            # family, by postId
│           │   ├── submit_wall_post_view_model.dart     # one-shot, not family-keyed
│           │   ├── reaction_view_model.dart             # family, by postId
│           │   └── wall_post_moderation_view_model.dart # family, by postId
│           ├── widgets/
│           │   ├── prayer_wall_post_form.dart
│           │   └── prayer_wall_post_tile.dart
│           └── screens/
│               ├── prayer_wall_screen.dart
│               └── submit_wall_post_screen.dart

supabase/migrations/
├── 00001–00016                                  # unchanged (Phases 1–7)
├── 00017_create_prayer_wall_tables.sql          # NEW
└── 00018_prayer_wall_rls_policies.sql           # NEW — no additive `profiles` policy needed
                                                  # this phase (posts are already public)

test/features/prayer_wall/                       # NEW — mirrors lib/features/prayer_wall
├── fakes/fake_prayer_wall_repository.dart
├── data/repositories/prayer_wall_repository_impl_test.dart
└── presentation/
    ├── providers/ (wall_posts, submit_wall_post_view_model, reaction_view_model,
    │               wall_post_moderation_view_model)
    └── widgets/ (prayer_wall_post_form, prayer_wall_post_tile)

docs/phase8/                                     # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
