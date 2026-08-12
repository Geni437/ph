# Phase 3 — Architecture Summary (Live Church)

## Scope

The sermons/podcasts/live-streaming feature — the first phase with real media playback (video and audio) and the first with a genuine local-storage need (offline downloads). Covers: browsing sermons, category filtering, client-side search, a Sermons/Podcasts split over one content list, on-demand video and audio playback, a YouTube Live "Watch Live" screen, bookmarks, playback history / "Continue Watching," and real offline audio downloads.

Three scope decisions confirmed with the client before implementation:
- **Live streaming via YouTube Live embed** (`youtube_player_iframe`), pointed at a video ID stored in `church_hub`'s `live_stream_status` table. No dedicated streaming infrastructure this phase.
- **Podcasts are not a separate content type.** The one `sermons` table (already existed from Phase 2) gained `audio_url` alongside `video_url`; "Podcasts" is a filtered, audio-first view over the same sermons, not a duplicate content model.
- **Downloads are real, audio-only.** Sermon audio is fetched to local device storage via `dio` + `path_provider`, tracked via a `shared_preferences`-backed registry — consistent with this codebase's repeated choice to avoid a local database (Hive/sqflite/Drift) for anything that doesn't strictly need one. Video stays YouTube-streamed and is never downloaded (not something `youtube_player_iframe` supports or YouTube's terms allow) — a deliberate scoping call, not an oversight.

## What this phase built on, and one deliberate non-move

- `lib/features/church_hub/domain/entities/live_stream_status.dart` / its provider **stayed in `church_hub`** — `live_church`'s Watch Live screen simply reads `church_hub`'s `liveStreamStatusProvider` directly (a one-directional dependency, not circular). Moving this data into `live_church` would have been a disruptive rework of already-shipped Phase 2 code for no functional gain. `LiveStreamStatus` gained one new field, `youtubeVideoId`, mapped from a new `live_stream_status.youtube_video_id` column.
- The `sermons` table (Phase 2, originally just `id, title, speaker, series, thumbnail_url, is_featured, published_at`) was `ALTER TABLE`d rather than replaced, exactly as Phase 2's migration comment anticipated.
- Phase 2's four non-interactive placeholders (`LiveStreamBanner`, `FeaturedSermonCard`, `NavigationCardsGrid`'s "Sermons" tile, `QuickActionsRow`'s "Watch Live" tile) are now wired to real destinations for the first time — the exact moment Phase 2 said they'd become tappable.

## New feature: `lib/features/live_church/`

- **Domain**: `Sermon`, `Category`, `SermonProgress`, `DownloadState` entities. Two repository interfaces:
  - `LiveChurchRepository` — one repository (not eight), since every method is "read/write one Supabase table for a cohesive concept" — the same reasoning `ChurchHubRepository` used in Phase 2. Methods take an explicit `userId` parameter (matching `ProfileRepository.getProfile(userId)`) rather than reaching into the auth feature directly, keeping the data layer decoupled from auth.
  - `DownloadRepository` — deliberately **separate**, since it's device-local-filesystem management, not a Supabase read/write, and doesn't fit the "one table each" shape of every other repository. Its implementation is the one place in this codebase that intentionally skips the datasource/repository split used everywhere else — there's no "remote vs. local mapping" to separate.
- **Data**: `LiveChurchRemoteDataSource` + `LiveChurchRepositoryImpl` (colocated provider, null-datasource-safe, same shape as `ChurchHubRepositoryImpl`); `DownloadRepositoryImpl` (wraps `dio` + `path_provider` + a JSON `shared_preferences` registry of `sermonId → local file path`).
- **Presentation**:
  - `categoriesProvider`, `sermonsProvider` — the two base fetches.
  - `playbackHistoryProvider` — the joined progress+sermon list; `continueWatchingProvider` is a **derived view** filtering out finished items, not a second fetch.
  - `sermonDetailProvider(sermonId)` — family provider for one sermon.
  - `bookmarkedSermonsProvider` + `BookmarkToggle` (an imperative `AsyncValue<void>` notifier, same shape as `LoginViewModel`) that invalidates the bookmarks list after a successful add/remove.
  - `SermonsFilter` (a Notifier holding search text + category + tab) and `filteredSermonsProvider`, a **pure, synchronous derived provider** filtering the already-fetched sermon list — search/category filtering is entirely client-side, not a server round-trip per keystroke.
  - `AudioPlayerViewModel` (`keepAlive`, wraps a `just_audio` `AudioPlayer`) — the single source of truth for what's currently playing, so a persistent mini-player survives navigation. Checks `DownloadRepository` for a local file before falling back to streaming `audioUrl`, and periodically (every 15s, and on pause/stop) saves playback progress.
  - `DownloadsViewModel` — per-sermon, family-keyed, autodispose `AsyncNotifier<DownloadState>` backing the download button's three visual states.
  - `currentUserIdProvider` — a small shared helper (throws if signed out) factored out once it was needed by more than one provider in this feature, mirroring `currentProfileProvider`'s pattern.
- **Widgets**: `SermonCard`, `CategoryChips`, `ContinueWatchingRow`, `DownloadButton`, `BookmarkButton`, `MiniAudioPlayerBar`.
- **Screens**: `SermonsScreen` (search + category chips + Continue Watching + Sermons/Podcasts tabs), `SermonDetailScreen` (video-or-audio playback + bookmark/download), `WatchLiveScreen`, `MySermonsScreen` (History + Bookmarks as two tabs of one screen, not two separate routes).

## Design decisions worth calling out

- **Video gets no persistent global controller; audio does.** Watching a video stopping when you navigate away is the expected default (matches YouTube's own app behavior); a podcast/sermon audio continuing in a mini-player while you keep browsing is the expected default for audio apps. `SermonDetailScreen` and `WatchLiveScreen` each own their own `youtube_player_iframe` controller locally and dispose it on navigation; `AudioPlayerViewModel` is `keepAlive` and lives at the app-shell level.
- **Podcasts tab changes tap behavior, not just filtering.** Tapping a sermon on the "Sermons" tab navigates to the detail screen (video-first); tapping on "Podcasts" starts audio playback immediately via the mini-player, no navigation. This is a real behavioral distinction between the two tabs, not cosmetic filtering.
- **One progress row per user per sermon**, regardless of whether they were watching video or listening to audio — a deliberate simplification over tracking per-media-type progress, which would add a column and branching logic for a distinction nothing in this phase's testing checklist asked for.
- **`MaxWidthCenter`** (new, `core/widgets/`) — caps and centers single-column list/detail content on tablet/desktop-width viewports rather than stretching it edge-to-edge. A lighter-weight responsiveness treatment than Phase 2's two-column tablet layout, appropriate here since sermon browsing/detail is read-like content, not several independent dashboard sections.

## New Supabase schema

`categories` (new table), `sermon_bookmarks` (new), `sermon_playback_progress` (new), plus `ALTER TABLE` additions to `sermons` (`description`, `video_url`, `audio_url`, `duration_seconds`, `category_id`) and `live_stream_status` (`youtube_video_id`). See `DATABASE_SCHEMA.md`.

## What's different about this phase's verification

Same live-project verification standard as Phase 2, plus a first: **real media playback was exercised against real files.** The already-seeded "Walking in Faith" sermon was updated with a real YouTube video ID, a real streamable MP3 URL, a category, and a description via the Supabase Management API's SQL endpoint (using the same personal access token already linked for CLI work — no service_role key needed), specifically so video/audio playback, bookmarking, and downloading were exercised against real, playable media rather than just structurally present columns. See `TEST_REPORT.md`.
