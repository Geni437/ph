# Phase 3 — Folder Structure

Only new/changed paths shown — everything from Phases 1–2 is unchanged except the four files noted under "Wiring Phase 2 forward," `app.dart`, `app_router.dart`/`app_routes.dart`, and `church_hub`'s `live_stream_status.dart`/`church_hub_repository_impl.dart` (one new field each).

```
lib/
├── app.dart                                      # + MiniAudioPlayerBar, alongside ConnectivityBanner
├── core/
│   ├── routing/
│   │   ├── app_router.dart                       # + /sermons, /sermons/:id, /sermons/my, /live
│   │   └── app_routes.dart                        # + sermons, mySermons, live, sermonDetail(id)
│   └── widgets/
│       └── max_width_center.dart                  # NEW — caps/centers content on wide viewports
└── features/
    ├── church_hub/
    │   ├── domain/entities/live_stream_status.dart      # + youtubeVideoId field
    │   ├── data/repositories/church_hub_repository_impl.dart  # + youtube_video_id mapping
    │   └── presentation/widgets/                   # 4 tiles/cards wired to real navigation:
    │       ├── live_stream_banner.dart              #   → /live when isLive
    │       ├── featured_sermon_card.dart             #   → /sermons/:id
    │       ├── navigation_cards_grid.dart            #   "Sermons" tile → /sermons
    │       └── quick_actions_row.dart                #   "Watch Live" tile → /live
    └── live_church/                                # NEW
        ├── domain/
        │   ├── entities/
        │   │   ├── sermon.dart                       # Sermon + hasAudio/hasVideo extension
        │   │   ├── category.dart
        │   │   ├── sermon_progress.dart              # SermonProgress + isFinished extension
        │   │   └── download_state.dart               # notDownloaded | downloading(progress) | downloaded
        │   └── repositories/
        │       ├── live_church_repository.dart
        │       └── download_repository.dart          # deliberately separate — see ARCHITECTURE_SUMMARY.md
        ├── data/
        │   ├── datasources/live_church_remote_datasource.dart
        │   └── repositories/
        │       ├── live_church_repository_impl.dart  # + colocated provider
        │       └── download_repository_impl.dart     # dio + path_provider + shared_preferences registry
        └── presentation/
            ├── state/
            │   ├── sermons_filter_state.dart          # SermonsFilterState, SermonsTab
            │   └── audio_player_state.dart
            ├── providers/
            │   ├── categories_provider.dart
            │   ├── sermons_provider.dart
            │   ├── sermon_detail_provider.dart        # family, by sermonId
            │   ├── playback_history_provider.dart     # + derived continueWatchingProvider
            │   ├── bookmarked_sermons_provider.dart   # + BookmarkToggle notifier
            │   ├── sermons_filter_provider.dart       # SermonsFilter notifier + filteredSermonsProvider
            │   ├── current_user_id_provider.dart      # shared, throws if signed out
            │   ├── audio_player_view_model.dart        # keepAlive, wraps just_audio
            │   └── downloads_view_model.dart           # family by sermonId, autodispose
            ├── utils/sermon_formatting.dart            # hand-rolled date/duration formatting
            ├── widgets/
            │   ├── sermon_card.dart
            │   ├── category_chips.dart
            │   ├── continue_watching_row.dart
            │   ├── download_button.dart
            │   ├── bookmark_button.dart
            │   └── mini_audio_player_bar.dart          # persistent app-shell widget
            └── screens/
                ├── sermons_screen.dart                 # search + categories + Sermons/Podcasts tabs
                ├── sermon_detail_screen.dart            # video-or-audio playback
                ├── watch_live_screen.dart
                └── my_sermons_screen.dart               # History + Bookmarks tabs

supabase/migrations/
├── 00001–00006                                     # unchanged (Phases 1–2)
├── 00007_create_live_church_tables.sql              # NEW
└── 00008_live_church_rls_policies.sql               # NEW

test/
├── features/live_church/                           # NEW — mirrors lib/features/live_church
│   ├── fakes/fake_live_church_repository.dart
│   ├── data/repositories/
│   │   ├── live_church_repository_impl_test.dart
│   │   └── download_repository_impl_test.dart       # uses a fake PathProviderPlatform (temp dir)
│   └── presentation/
│       ├── providers/ (categories, playback_history, bookmarked_sermons, sermons_filter)
│       └── widgets/ (sermon_card, category_chips, download_button, bookmark_button)

docs/phase3/                                         # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
