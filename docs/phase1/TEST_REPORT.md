# Phase 1 — Test Report

Covers the full expanded Phase 1 scope: the original foundation plus the Authentication feature, reusable inputs, session-driven routing, and the offline banner.

## Static analysis

```
flutter analyze
No issues found!
```

Runs clean under `very_good_analysis` (strict) with four deliberately-disabled rules documented inline in `analysis_options.yaml` (`always_use_package_imports`, `omit_local_variable_types`, `lines_longer_than_80_chars`, `one_member_abstracts` — each is a style choice, not a suppressed defect).

## Automated tests

```
flutter test
...
All tests passed!
```

**41/41 passing.** All are behavioral (no `expect(true, true)` placeholders):

**Foundation (unchanged from the original Phase 1 report):**
- `app_theme_test.dart` — light/dark `ThemeData` build correctly and are visually distinct.
- `premium_button_test.dart` — tap fires callback; disabled state ignores taps; loading state shows a spinner and suppresses taps.
- `splash_screen_test.dart` — renders design-system content; theme toggle flips `Theme.of(context).brightness` via the real `AppThemeMode` notifier + persisted `shared_preferences`; "Refresh status" exercises the real domain → repository → datasource round trip.

**New this phase:**
- `app_user_test.dart` — `AppUser` Freezed equality, `copyWith`, nullable `displayName`.
- `auth_repository_impl_test.dart` — with a `null` datasource (unconfigured), every method returns the expected `Failure.network(...)` instead of throwing, `authStateChanges` emits `unauthenticated` once and completes, `currentUser` is `null`; with a `mocktail`-mocked `AuthRemoteDataSource` throwing `AuthException`, asserts `ExceptionMapper` correctly produces a `ServerFailure` with the exception's message.
- `login_view_model_provider_test.dart` / `register_view_model_provider_test.dart` — using a hand-written `FakeAuthRepository` (test double, not a mock, so success/failure per call is trivially controllable) overridden into a `ProviderContainer`, assert the real `AsyncLoading` → `AsyncData`/`AsyncError` state machine.
- `login_screen_test.dart` / `register_screen_test.dart` / `forgot_password_screen_test.dart` — empty-form submission shows the correct validation errors; mismatched confirm-password is caught; a successful send transitions `ForgotPasswordScreen` to its confirmation state.
- `premium_text_field_test.dart` — label/hint/error rendering, `onChanged` firing, the obscure-text toggle actually flipping `TextField.obscureText`, disabled fields ignoring input.
- `connectivity_banner_test.dart` — hidden while online, visible while offline, tapping retry doesn't throw.
- `app_router_test.dart` — the real `redirect` logic: an `unauthenticated` status redirects away from `/` to `/login`; an `authenticated` status while on an auth route redirects back to `/`. Exercises the actual `GoRouterRefreshStream`/provider wiring, not a reimplementation of the redirect logic in the test.

`google_fonts` logs an expected, harmless fallback warning during tests (fonts aren't bundled as test assets and `allowRuntimeFetching` is disabled to keep tests hermetic/offline) — this does not affect pass/fail.

## A real Flutter gotcha this test suite caught

`TextFormField` injects its `validator`'s returned error string into the field's `InputDecoration` **internally**, regardless of what decoration is passed to it — so `PremiumTextField`'s own custom error-text rendering initially duplicated Flutter's built-in one (two identical error `Text` widgets in the tree, one visible, one not). Caught by `login_screen_test.dart`/`register_screen_test.dart` failing with "Found 2 widgets" errors. Fixed by setting `errorStyle: TextStyle(height: 0, fontSize: 0)` to make Flutter's own instance invisible, since it cannot be omitted outright. See `BUGS_FIXED.md`.

## Manual / device verification

- `flutter build apk --debug` succeeded (both this phase and the prior).
- App installed and ran on a **physical Samsung Galaxy Note 20 (Android 13, API 33)** via `flutter run`. The user visually confirmed the `LoginScreen` (gradient background, email/password fields, Sign In button) renders correctly. The `connectivity_plus` platform channel registered successfully on-device.
- The debug (VM service) connection dropped once mid-session ("Lost connection to device") after a screen rotation — no Dart exception was logged before that, and the user confirmed the app was still running correctly on-device afterward, so this reads as a USB/ADB blip rather than an app fault.
- No iOS device/simulator available in this (Windows) environment — iOS was verified via successful compilation/analysis only, not a live run.

## Not covered in this phase (by design, documented rather than silently skipped)

- Golden/visual-regression tests — deferred; the visual language will still shift as feedback comes in.
- Live Supabase round-trips (`signInWithPassword`, `signUp`, `resetPasswordForEmail`, `updateUser`) — no project exists yet.
- The `handle_new_user()` trigger's actual execution against real Postgres — reviewed by eye, not run.
- The password-reset deep link end-to-end (real email, real tap, OS invoking the app via the custom scheme) — requires a live project and on-device testing, can't be simulated in this environment.
- Session persistence across real app restarts.
