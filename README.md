# Awaken City Church

A premium church ecosystem app (formerly developed under the working name "Kingdom Platform"). Flutter + Riverpod + go_router + Freezed on the frontend, Supabase (Postgres/Auth/Storage/Realtime/Edge Functions) on the backend.

## Status

**Phases 1–12 complete**, plus Phase 14 (this phase — Optimization, Security, Docs, Release). **Phase 13 (AI Bible Assistant) was explicitly skipped** by direct client instruction and was never built. See `docs/phase1/` through `docs/phase12/` and `docs/phase14/` for each phase's architecture summary, folder structure, database schema, test report, known issues, bugs fixed, and remaining risks. Work was built strictly phase-by-phase with sign-off between phases.

**A live Supabase project is connected** (see `env/dev.json`, gitignored). Before onboarding real users, read `docs/DEPLOYMENT.md`'s pre-launch checklist — it consolidates the open items every phase's own `KNOWN_ISSUES.md` has flagged (the still-undecided email-confirmation setting from Phase 2, seeded placeholder content across most features, no in-app admin authoring UI for several catalog-style features, FCM never wired up, no release keystore yet).

Full roadmap: Phase 1 Foundation → Phase 2 Church Hub → Phase 3 Live Church → Phase 4 Giving → Phase 5 Events → Phase 6 Ministries → Phase 7 Prayer Requests → Phase 8 Prayer Wall → Phase 9 Spiritual Growth Tracker → Phase 10 Dream Journal → Phase 11 Testimony Tracker → Phase 12 Bible Study Academy → ~~Phase 13 AI Bible Assistant~~ (skipped) → Phase 14 Optimization/Security/Docs/Release.

## Running locally

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerate *.g.dart / *.freezed.dart after model/provider changes
flutter run --dart-define-from-file=env/dev.json           # env/dev.json holds the live project's URL/anon key
```

Running `flutter run` without `--dart-define-from-file` still works — the app boots cleanly with no backend configured (every repository returns a graceful `Failure` instead of crashing), which is useful for pure UI iteration.

See `docs/DEPLOYMENT.md` for environment setup, how migrations are applied in this environment, release build steps, and the current signing/release status.

## Architecture

Feature-first Clean Architecture: `lib/core/**` holds cross-cutting concerns (theming, routing, network, error handling, DI, shared widgets); each `lib/features/<name>/**` is split into `presentation/` (screens, widgets, Riverpod ViewModels), `domain/` (entities, repository interfaces), and `data/` (repository implementations, datasources). `lib/features/auth/` and `lib/features/church_hub/` are the reference implementations — copy their structure when starting a new feature.

State management and DI both go through Riverpod (`riverpod_generator`, `@riverpod` codegen) — no manual `Provider()` construction, no `get_it`. Errors cross layer boundaries as a hand-rolled `Result<T>`/`Failure` (`lib/core/error/`), never as raw exceptions.

Branding (name, logo, color palette) lives entirely behind `lib/core/config/app_config.dart` (`AppConfig.appName`) and `lib/core/theming/app_colors.dart` — a future rebrand only ever touches those two files plus the platform-native display-name strings (`android/app/src/main/AndroidManifest.xml`'s `android:label`, `ios/Runner/Info.plist`'s `CFBundleDisplayName`).

## Supabase

Schema lives as versioned SQL in `supabase/migrations/` (28 migrations across Phases 1–14). See `docs/DEPLOYMENT.md` for exactly how to apply them in this environment — `supabase db push` cannot authenticate against this project's connection pooler here, so every migration since Phase 11 has been applied via the Supabase Management API's SQL endpoint instead, with each one recorded into `supabase_migrations.schema_migrations` afterward to keep the CLI's own bookkeeping consistent.

Church Hub content (daily verse/declaration, announcements, service times, prayer focus, live-stream status) and every other admin-managed catalog table (funds, categories, ministry categories, dream tags, growth habits, Bible Study courses/lessons) has no in-app admin editor yet — manage it directly via Supabase Studio's table editor or direct SQL.
