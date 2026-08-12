# Phase 1 — Architecture Summary

This covers the full Phase 1 scope: the foundation (project scaffold, design system, core infra) plus the Authentication feature, reusable inputs, session management, and an offline-graceful-degradation foundation added when the client expanded Phase 1's deliverable list. See `FOLDER_STRUCTURE.md` for the complete file tree and `DATABASE_SCHEMA.md` for the Supabase schema.

## Layering

Feature-first Clean Architecture: `lib/core/**` holds cross-cutting concerns (theming, routing, network, error handling, logging, DI, shared widgets). Each `lib/features/<name>/**` splits into:

- **`domain/`** — entities (Freezed value objects) and repository *interfaces*. No dependency on Flutter widgets, Supabase, or any other feature.
- **`data/`** — datasources (thin wrappers over an SDK, throwing raw exceptions) and repository *implementations* (catch exceptions, convert to `Failure` via `ExceptionMapper`, return `Result<T>`). Repository providers are colocated with their implementation.
- **`presentation/`** — screens (`ConsumerWidget`/`ConsumerStatefulWidget`), reusable feature-local widgets, and Riverpod ViewModels (ViewModel-per-screen for anything with imperative actions; a plain `@riverpod` function for read-only derived state).

`features/splash` is the reference implementation of this pattern; `features/auth` is the second, proving the pattern holds for a feature with real async I/O, error states, and multi-screen navigation.

## State management & DI

Riverpod via `riverpod_generator` (`@riverpod` codegen) exclusively — no manual `Provider()` construction, no `get_it`. Two provider shapes are used:

- **Function providers** (`@riverpod T name(Ref ref)`) for read-only values/streams derived from other providers (e.g. `dioClient`, `authRepository`, `authStateChanges`, `isOnline`).
- **Class providers** (`@riverpod class Name extends _$Name`) for anything with imperative methods and mutable state (`AppThemeMode`, `LoginViewModel`, `RegisterViewModel`, `ForgotPasswordViewModel`, `ResetPasswordViewModel`, `DeepLinkHandler`).

Core providers are colocated with the thing they construct (e.g. `dio_client.dart` holds both the `Dio` construction and its provider); `core/di/providers.dart` is only a thin barrel re-export for convenience imports, not where any logic lives.

## Error handling

A hand-rolled Freezed `Result<T>` (`Success<T>` / `ResultFailure<T>`, with `.fold()`/`.dataOrNull`/`.failureOrNull` extensions) replaces exceptions as the cross-layer-boundary contract — chosen over a full FP `Either` library (e.g. `fpdart`) to stay idiomatic to a codebase that already leans on Freezed everywhere. `Failure` is a sealed union (`network`/`server`/`cache`/`validation`/`unexpected`). `ExceptionMapper.toFailure(Object)` is the single place `DioException`/`PostgrestException`/`AuthException` get translated — repositories never let a raw SDK exception escape past their own boundary.

**Note on scope:** extension methods (like `Result`'s `.fold()`) are only visible in a file that directly imports the library declaring them — a transitive import through another file does *not* bring extensions into scope. This tripped up the initial auth ViewModel implementations (documented in `BUGS_FIXED.md`) and is worth remembering as new features are added.

## Authentication & session management

- **`AuthRepository`** (domain contract): `signIn`, `signUp`, `signOut`, `sendPasswordResetEmail`, `completePasswordReset`, `authStateChanges` (a `Stream<AuthStatus>`), `currentUser`.
- **`AuthRepositoryImpl`** wraps `AuthRemoteDataSource` (a thin pass-through to `SupabaseClient.auth`). When `supabaseClientProvider` is `null` (no project configured), every method returns `Failure.network(message: 'Authentication service is not configured.')` instead of throwing, and `authStateChanges` emits a single `AuthStatus.unauthenticated()` — the app boots to the login screen cleanly even with zero backend configured.
- **`AppUser`** is the domain-layer user entity — named `AppUser` rather than `AuthUser` because `supabase_flutter` (via `package:supabase`) already exports its own class named `AuthUser`, which collides.
- **Session-driven routing**: `appRouter`'s `redirect` callback is driven by `GoRouterRefreshStream<AuthStatus>` — a `ChangeNotifier` that both feeds `GoRouter(refreshListenable:)` *and* tracks the latest `AuthStatus` itself. `redirect` reads that tracked value directly, rather than a separately-subscribed Riverpod provider watching the same stream — two independent subscriptions to one stream would race (this raced and failed in initial testing; see `BUGS_FIXED.md`). Unauthenticated users are redirected to `/login`; authenticated users on an auth route are redirected to `/`. `SplashScreen` itself remains auth-unaware — all gating lives in the router.
- **Profile provisioning**: a `handle_new_user()` Postgres trigger (not a client-side insert after `signUp()`) creates the `profiles` row, because Supabase's default email-confirmation flow means there's no authenticated session immediately after `signUp()` returns — a client-side insert would fail the `profiles_insert_own` RLS policy until the user confirms and signs in.
- **Password reset deep link**: a custom URL scheme (`kingdomplatform://reset-callback`, registered in the Android manifest and iOS `Info.plist`) caught by `app_links`, routing to `ResetPasswordScreen`. Supabase's SDK exchanges the recovery token for a session automatically; the deep-link handler's only job is navigation.

## Offline foundation (graceful degradation only)

`isOnlineProvider` (`connectivity_plus`) streams reachability; `ConnectivityBanner` (composed once in `app.dart`'s `MaterialApp.router(builder:)`) shows a slim "You're offline" banner with a manual re-check affordance whenever it's false. No local database or write queue — that was an explicit non-goal for this phase.

## Design system

Unchanged from the original foundation: the "Sanctuary" palette (deep indigo/plum + muted gold, warm ivory/charcoal neutrals), Fraunces + Inter typography, and spacing/radius/elevation tokens. One addition: **`PremiumTextField`**, the base reusable input (label above the field, animated focus/error border, optional obscure-text toggle and prefix icon) — the first widget in the design system to surface a real Flutter gotcha: `TextFormField` injects the validator's error message into its `InputDecoration` internally regardless of what's passed in, so a custom error-rendering widget must visually suppress Flutter's own (via `errorStyle: TextStyle(height: 0, fontSize: 0)`) rather than simply omitting `errorText` — omitting it doesn't prevent Flutter from showing it anyway. `PremiumAppBar` also gained an optional `leading` slot (for the auth screens' back button) — a small, backward-compatible widening of an existing widget's API.
