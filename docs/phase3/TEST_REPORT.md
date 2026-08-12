# Phase 3 — Test Report (Live Church)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–2 — no new rule exceptions were needed. Two packages (`path_provider_platform_interface`, `plugin_platform_interface`) were promoted from transitive to explicit `dev_dependencies` once `download_repository_impl_test.dart` imported them directly, to satisfy `depend_on_referenced_packages` — the same pattern Phase 1 hit with `riverpod`/`riverpod/misc.dart`.

## Automated tests

```
flutter test
...
All tests passed!
```
**102/102 passing** (up from Phase 2's 68 — 34 new tests this phase, no regressions).

**New this phase:**
- `live_church_repository_impl_test.dart` — all 8 methods return `Failure.network` when unconfigured (null datasource, never throws); a `mocktail`-mocked datasource proves `PostgrestException` → `ServerFailure` mapping, a successful sermon-row → domain-entity mapping (including the nested `categories(name)` join and `hasAudio`/`hasVideo`), and that `getPlaybackHistory` filters out any row whose joined sermon came back null.
- `download_repository_impl_test.dart` — the one repository in this codebase that talks to the real filesystem in tests. Redirects `path_provider`'s platform channel to a real temp directory via a hand-written `FakePathProviderPlatform` (`extends PathProviderPlatform with MockPlatformInterfaceMixin`), and mocks `dio`'s `download()` call to write bytes to the requested path and invoke the progress callback — so the registry logic (mark downloaded, look up local path, delete) is exercised against real file I/O without touching a real device. Covers: not-downloaded state, a validation `Failure` when a sermon has no `audioUrl`, a full download → `isDownloaded`/`getLocalPath` round-trip with progress callbacks observed, and delete removing both the file and the registry entry.
- `categories_provider_test.dart` — `AsyncData`/`AsyncError` transitions via `FakeLiveChurchRepository`, the same shape as Phase 2's section-provider tests.
- `playback_history_provider_test.dart` — `playbackHistoryProvider` resolves both progress rows; `continueWatchingProvider` is asserted to be a **filter over that same data**, not a second fetch — it excludes the fixture whose `positionSeconds >= durationSeconds - 5` (finished) and keeps the one still in progress.
- `bookmarked_sermons_provider_test.dart` — a full toggle round-trip against one `ProviderContainer` kept alive across three awaited state changes (add → present, remove → absent again), verifying `BookmarkToggle.toggle()` actually invalidates and re-fetches `bookmarkedSermonsProvider` rather than just mutating local state.
- `sermons_filter_provider_test.dart` — `filteredSermonsProvider`'s pure filtering logic: no filter passes everything through; category filter narrows to sermons in that category; search matches title/speaker/series case-insensitively; the Podcasts tab excludes a video-only fixture sermon that has no `audioUrl`.
- `sermon_card_test.dart` — renders title/speaker; invokes `onTap`.
- `category_chips_test.dart` — renders "All" plus one chip per category with "All" selected by default; selecting a category chip updates `sermonsFilterProvider`'s `categoryId` and the chip's own selected state.
- `download_button_test.dart` — all three visual states (not downloaded, downloading with an accessible `"Downloading, N percent"` semantics label, downloaded) via a hand-written `FixedDownloadsViewModel` that pins the state instead of exercising the real repository; a fourth test confirms the button renders nothing at all for a sermon with no audio.
- `bookmark_button_test.dart` — tapping toggles the icon from `bookmark_border` to `bookmark` and back, against the real `BookmarkToggle` notifier and a fake repository.

**Explicitly unverifiable by automated tests, flagged not faked** (same honesty standard as every prior phase's live-backend caveats):
- Actual YouTube playback, live or on-demand (`youtube_player_iframe` drives a real WebView/IFrame — nothing meaningful to assert against in a widget test).
- Actual audio playback/seeking through `just_audio`'s real platform channel.
- An actual file download completing against a real network host (the automated test above mocks `dio` and only proves the *registry* logic; the manual verification below is what proves a real download works end to end).

## Manual / live-backend verification

1. **Migrations applied for real.** `supabase db push` applied `00007_create_live_church_tables.sql` and `00008_live_church_rls_policies.sql` to the live project with no errors.
2. **Real playable media seeded.** The Phase 2 seed sermon ("Walking in Faith") was updated via the Supabase Management API's SQL endpoint — using the already-linked personal access token, not the service_role key — with a real YouTube video ID, a real streamable MP3 URL, a duration, a description, and a link to a newly-inserted `categories` row.
3. **Rebuilt and installed on the connected physical Android device** (Samsung Galaxy Note 20) with `--dart-define-from-file=env/dev.json`, so the app actually points at the live project rather than running in unconfigured (null-datasource) mode.
4. **User-confirmed on-device**: after install and launch against the live backend, the app "looks good so far" — dashboard loads, and the Phase 3 navigation surfaces (Sermons/Watch Live tiles, featured sermon card, live stream banner) are in place.

## Not covered (documented, not silently skipped)

- The manual walkthrough above confirms the app launches and connects correctly post-Phase-3-changes; it does **not** substitute for a full manual pass through every interaction in the phase plan's verification checklist (search narrowing, category filtering, YouTube playback actually starting, a download surviving airplane mode, bookmark/continue-watching round-tripping across an app restart). Those remain the client's/team's follow-up manual QA pass before Phase 4, same caveat structure as Phase 2's live-verification section.
- iOS was not verified live this phase either (same Windows-only environment constraint as every phase so far).
