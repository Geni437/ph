# Phase 1 — Build Summary

> **Addendum:** the client later expanded Phase 1's scope to include full Authentication, reusable inputs, session-driven routing, and an offline-graceful-degradation foundation, on top of everything described below. That work is documented in `ARCHITECTURE_SUMMARY.md`, `FOLDER_STRUCTURE.md`, and `DATABASE_SCHEMA.md` (all in this folder) and reflected in the updated `TEST_REPORT.md`, `KNOWN_ISSUES.md`, `BUGS_FIXED.md`, and `REMAINING_RISKS.md`. This file is kept as-is below as the historical record of the original, narrower foundation build.

**Original scope:** Foundation & scaffolding only. No business features (auth, sermons, giving, community) were built — those were originally slated for later phases before the client expanded this phase. See `C:\Users\Mac\.claude\plans\snuggly-hatching-brooks.md` for the approved plan this phase implements.

## What was built

- **Project scaffold** — `flutter create` (Android + iOS only), package id `com.kingdomplatform.app` / Dart package `kingdom_platform`.
- **Clean Architecture folder structure** — `lib/core/**` (config, theming, routing, network, error, logging, constants, widgets) and `lib/features/splash/**`, the latter exercising all three layers (presentation → domain → data) as the copyable template for Phase 2's `auth` feature.
- **Design system ("Sanctuary")** — hand-tuned light/dark `ColorScheme` (`app_colors.dart`, `app_color_scheme.dart`), Fraunces + Inter type scale via `google_fonts` (`app_typography.dart`), spacing/radius/elevation tokens, and an assembled `ThemeData` (`app_theme.dart`).
- **Base widgets** — `PremiumCard` (surface/gradient/glass variants, press animation), `PremiumButton` (primary/secondary/tertiary, loading state, press animation), `PremiumAppBar` (glass/solid), `ResponsiveLayoutBuilder` (phone/tablet/desktop breakpoints).
- **Core infra** — Riverpod (`riverpod_generator`, `@riverpod` codegen) throughout; `Dio` client provider; guarded `Supabase` client/initializer provider that no-ops safely when no project is configured; `go_router` with a single route to `SplashScreen`; a hand-rolled `Failure`/`Result<T>` Freezed union plus a Dio/Supabase → `Failure` exception mapper; a thin `AppLogger`.
- **`SplashScreen`** — the one non-business screen this phase ships: glass app bar with a working light/dark toggle (persisted via `shared_preferences`), a gradient hero section with a glass `PremiumCard`, and a "Refresh status" `PremiumButton` that round-trips through the domain repository → local datasource (a real, working async call — not a stub).
- **Supabase-as-code** — `supabase/migrations/00001–00003` (`profiles` table + enum role, generic `updated_at` trigger, RLS policies including an `is_admin()` `security definer` helper and a self-role-promotion guard), plus `supabase/config.toml` for local Supabase CLI use. No live Supabase project exists yet, per the client's Phase 1 scope decision.
- **Env handling** — `--dart-define-from-file` based config (`lib/core/config/env.dart`, `env/dev.json.example`), so the app boots cleanly with no Supabase keys configured.

## Deviations from the approved plan (and why)

1. **Typography delivery: `google_fonts` package instead of vendored static font assets.** The plan's default was to vendor Fraunces/Inter as bundled `.ttf` assets for offline reliability. Both fonts ship as variable fonts with axis tags on Google's font repo, which makes hand-vendoring the exact static weights error-prone. `google_fonts` is the standard, well-maintained Flutter approach and caches fonts on-device after first fetch. No `assets/fonts` folder was created as a result.
2. **`riverpod_lint` / `custom_lint` dropped.** These packages' dependency chains conflict with `freezed_annotation ^3.1.0` and the Dart 3.11.4 SDK's `meta` pin — no resolvable version combination exists today. `very_good_analysis` (strict) is in place; Riverpod-specific static analysis is deferred until the ecosystem catches up.
3. **`riverpod`/`riverpod_annotation` pinned below latest** (`3.2.1` / `4.0.2` instead of `3.3.2` / `4.0.3`) for the same reason — the newest combination requires a newer `meta` than the Flutter SDK currently pins.
4. **No `assets/icons`, `assets/images`, or `l10n/app_en.arb` scaffolding.** These were listed in the original plan as forward-looking placeholders; they were dropped because they'd be empty scaffolding with no content, which cuts against "never generate placeholder code." They'll be added in the phase that first needs them.
5. **Windows/web platforms not enabled.** Only Android + iOS were scaffolded, per the client's confirmed platform scope.

## Verification performed

- `flutter analyze` — clean (see Test Report).
- `flutter test` — all 9 tests pass (see Test Report).
- `dart run build_runner build` — codegen succeeds (15 generated files: `.freezed.dart` / `.g.dart`).
- `flutter build apk --debug` — succeeds, producing `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter run` on a **physical device** (Samsung Galaxy Note 20, Android 13/API 33) — app launched, and the user visually confirmed the gradient hero, frosted-glass "Welcome" card, and the light/dark toggle all render and behave as designed.
- No iOS device/simulator was available in this environment (Windows host), so iOS was verified only via `flutter analyze`/compilation, not a live run. Flag for a macOS-side smoke test before Phase 2 sign-off if iOS parity matters immediately.
- Supabase migrations were reviewed for SQL correctness but not applied to a live or local Postgres — the Supabase CLI isn't installed in this environment, and the client's Phase 1 scope explicitly treats this as optional/deferred.
