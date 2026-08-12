# Kingdom Platform (temporary name)

A premium church ecosystem app. Flutter + Riverpod + go_router + Freezed on the frontend, Supabase (Postgres/Auth/Storage/Realtime/Edge Functions) on the backend.

## Status

**Phase 2 (Church Hub) complete**, on top of Phase 1 (Foundation, Design System, and Authentication). See `docs/phase1/` and `docs/phase2/` for each phase's architecture summary, folder structure, database schema, test report, known issues, bugs fixed, and remaining risks. Work is built strictly phase-by-phase with sign-off between phases — do not start Phase 3 work without explicit approval.

**A live Supabase project is now connected** (see `env/dev.json`, gitignored) — this is no longer a schema-only/no-backend project. Before onboarding real users, read `docs/phase2/KNOWN_ISSUES.md` #1: email confirmation is currently disabled on that project as a dev-time convenience and needs a deliberate decision before launch.

Full roadmap: Phase 1 Foundation → Phase 2 Church Hub → Phase 3 Live Church → Phase 4 Giving → Phase 5 Events → Phase 6 Ministries → Phase 7 Prayer Requests → Phase 8 Prayer Wall → Phase 9 Spiritual Growth Tracker → Phase 10 Dream Journal → Phase 11 Testimony Tracker → Phase 12 Bible Study Academy → Phase 13 AI Bible Assistant → Phase 14 Optimization/Security/Docs/Release.

## Running locally

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerate *.g.dart / *.freezed.dart after model/provider changes
flutter run --dart-define-from-file=env/dev.json           # env/dev.json holds the live project's URL/anon key
```

Running `flutter run` without `--dart-define-from-file` still works — the app boots cleanly with no backend configured (every repository returns a graceful `Failure` instead of crashing), which is useful for pure UI iteration.

## Architecture

Feature-first Clean Architecture: `lib/core/**` holds cross-cutting concerns (theming, routing, network, error handling, DI, shared widgets); each `lib/features/<name>/**` is split into `presentation/` (screens, widgets, Riverpod ViewModels), `domain/` (entities, repository interfaces), and `data/` (repository implementations, datasources). `lib/features/auth/` and `lib/features/church_hub/` are the reference implementations — copy their structure when starting a new feature.

State management and DI both go through Riverpod (`riverpod_generator`, `@riverpod` codegen) — no manual `Provider()` construction, no `get_it`. Errors cross layer boundaries as a hand-rolled `Result<T>`/`Failure` (`lib/core/error/`), never as raw exceptions.

## Supabase

Schema lives as versioned SQL in `supabase/migrations/` (six migrations so far: `profiles` + auth triggers/RLS from Phase 1, Church Hub content tables + RLS from Phase 2). Apply migrations with the Supabase CLI:

```bash
npx supabase link --project-ref <your-project-ref>   # needs SUPABASE_ACCESS_TOKEN env var or `supabase login`
npx supabase db push
```

Church Hub content (daily verse/declaration, announcements, service times, prayer focus, live-stream status) has no in-app admin editor yet — manage it directly via Supabase Studio's table editor.
