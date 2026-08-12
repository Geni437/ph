# Phase 1 — Known Issues

## Carried over from the original (narrower) Phase 1

1. **Supabase migrations are unverified against a real Postgres instance.** All four migrations in `supabase/migrations/` were reviewed by hand for correctness but never executed — the Supabase CLI isn't installed in this environment, and there's no live project yet. Run `supabase start` + `supabase db reset` (or apply against a real project) before Phase 2 starts writing real data.
2. **iOS has not been run on a device or simulator.** This environment is Windows-only. Android was verified live on a physical device; iOS compilation wasn't independently checked beyond static analysis. Confirm on a Mac before shipping.
3. **`riverpod`/`riverpod_annotation`/`riverpod_generator` are pinned slightly below latest** because the newest versions require a `meta` version newer than the current Flutter SDK (3.41.6) pins. Re-check `flutter pub outdated` when upgrading the Flutter SDK.
4. **No Riverpod-specific lint (`riverpod_lint`) is active**, same dependency-conflict reason as #3.
5. **`google_fonts` fetches Fraunces/Inter at runtime on first launch** rather than bundling them as assets — requires network access on first launch per device.
6. **No app icon or native splash-screen branding has been set** — still Flutter's default `flutter create` launcher icon.

## New this phase (Authentication)

7. **No live Supabase project — every real auth round-trip is unverified.** `signInWithPassword`, `signUp`, `resetPasswordForEmail`, and `updateUser` have only been exercised against mocked/faked datasources in tests. The app is structured to work the moment real credentials are supplied (`Failure.network` is returned instead of crashing when unconfigured), but actual sign-in/sign-up behavior against a real project has not been observed.
8. **The `handle_new_user()` trigger (`00004`) has not fired against real Postgres.** It's reviewed for correctness (matches the `profiles` schema, avoids the RLS timing issue it's designed to avoid) but only a real `supabase start` + real signup will prove the `raw_user_meta_data ->> 'display_name'` contract actually works end-to-end.
9. **The password-reset deep link is entirely unverified end-to-end.** The Android intent-filter and iOS `CFBundleURLTypes` are in place and the app-side `app_links` listener is wired, but nothing can prove the OS actually invokes the app via `kingdomplatform://reset-callback` without a live project, a real email, and a real device tap.
10. **`RegisterScreen` has no "check your email to confirm" messaging.** If the live Supabase project has email confirmation enabled (the Supabase default), `signUp()` succeeds but returns a user with no active session — `authStateChanges` stays `unauthenticated`, so the router won't redirect, and `RegisterScreen` currently just sits there with no error *and* no success feedback. `ForgotPasswordScreen` already has this exact pattern (a `_submitted` confirmation state) — `RegisterScreen` should get the equivalent before this ships to real users. Flagged rather than fixed now, since it depends on knowing the live project's confirmation setting.
11. **`ExceptionMapper` doesn't distinguish auth error subtypes.** All `AuthException`s (invalid credentials, rate-limited, email-already-registered, etc.) currently map to the same generic `Failure.server`. The UI shows whatever message Supabase's SDK provides verbatim, which is usually fine, but there's no structured way to special-case any of them (e.g. show a "resend confirmation" link specifically for an unconfirmed-email error) without inspecting the message string.
12. **No rate-limiting or lockout UX** for repeated failed login attempts — relies entirely on whatever Supabase's own auth rate limits do server-side.
