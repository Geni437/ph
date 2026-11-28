# Deployment & Release Runbook

This is the one consolidated operational doc for running, deploying, and eventually shipping this app — the per-phase `docs/phaseN/` files cover feature-level detail; this file covers environment setup, build/release mechanics, and a pre-launch checklist.

## Environment setup

The app reads Supabase configuration via `--dart-define-from-file`, never hardcoded. `env/dev.json` (gitignored — never commit it) holds the live project's public values:

```json
{
  "SUPABASE_URL": "https://<project-ref>.supabase.co",
  "SUPABASE_ANON_KEY": "<anon key>",
  "STRIPE_PUBLISHABLE_KEY": "<stripe publishable key>"
}
```

`env/dev.json.example` shows the shape without real values and **is** committed. Both the anon key and the Stripe publishable key are safe to ship inside the compiled app (that's what they're for) — they are not secrets in the same sense as a service-role key or a Stripe secret key, neither of which this app's client code ever touches.

The Supabase project ref currently in use is linked locally via `supabase/.temp/project-ref` (gitignored, machine-local). To link a fresh checkout:

```bash
npx supabase link --project-ref <project-ref>
```

### Admin-only: media server upload token

Uploads to the self-hosted media server (`server/api`) need its `API_AUTH_TOKEN`. That one **is** a secret, so it lives in its own gitignored `env/admin.json` (shape in `env/admin.json.example`) and is passed **only to admin builds**, as a second file:

```bash
flutter build apk --flavor admin -t lib/main_admin.dart --release \
  --dart-define-from-file=env/dev.json --dart-define-from-file=env/admin.json
flutter build windows -t lib/main_admin.dart --release \
  --dart-define-from-file=env/dev.json --dart-define-from-file=env/admin.json
```

Never pass `env/admin.json` to a Members App build. Anyone holding an admin build can extract the token from it, so treat admin installers as sensitive, and rotate the token (server's `start-api.bat` and `env/admin.json` together) if one leaks or an admin leaves.

## Applying migrations

The intended path is the standard Supabase CLI:

```bash
SUPABASE_ACCESS_TOKEN=<personal access token> npx supabase db push
```

**In this development environment, that command cannot authenticate against the project's connection pooler** (`failed to connect to postgres: ... password authentication failed`), even with a valid access token — the CLI's `db push` needs the database password specifically, not just an API token, and that password wasn't available here. Every migration since Phase 11 (`00023` onward) was instead applied via the Supabase **Management API's SQL endpoint**:

```bash
curl -X POST "https://api.supabase.com/v1/projects/<project-ref>/database/query" \
  -H "Authorization: Bearer <personal access token>" \
  -H "Content-Type: application/json" \
  -d "{\"query\": \"<migration SQL>\"}"
```

...followed by manually recording the applied migration into the CLI's own bookkeeping table, so `supabase migration list` still reports correctly:

```sql
insert into supabase_migrations.schema_migrations (version, name)
values ('00028', 'add_performance_indexes');
```

If a real database password becomes available, `supabase db push` will work directly and this workaround is no longer needed — nothing about the migrations themselves depends on which path applied them.

## Building

```bash
# Debug (default signing, for local testing / this project's own device verification)
flutter build apk --debug --dart-define-from-file=env/dev.json

# Release (see "Signing status" below — currently still debug-signed)
flutter build apk --release --dart-define-from-file=env/dev.json

# Play Store bundle format, once real signing exists
flutter build appbundle --release --dart-define-from-file=env/dev.json
```

## Signing status

- **Android**: `android/app/build.gradle.kts` currently points the `release` build type at the **debug** signing config (`signingConfig = signingConfigs.getByName("debug")`). `flutter build apk --release` succeeds and produces an installable, optimized release build, but it is **not** signed with a real release key and cannot be uploaded to the Play Store as-is.
- **A real release keystore has deliberately not been generated yet.** This was a conscious decision, not an oversight: generating one is effectively irreversible — if the `.jks` file or its passwords are ever lost, the app can never be updated again under the same identity on the Play Store, so this should happen once, deliberately, when actually ready to publish. When that time comes:
  1. `keytool -genkey -v -keystore <path>.jks -keyalg RSA -keysize 2048 -validity 10000 -alias <alias>`
  2. Store the resulting `.jks` file and its two passwords (keystore + key) somewhere durable and backed up **outside this repository** — a password manager or a secrets vault, never committed, never only on one machine.
  3. Add a `android/key.properties` (gitignored) pointing at it, and update `signingConfigs` in `android/app/build.gradle.kts` to use it for the `release` build type.
- **iOS**: `CODE_SIGN_STYLE = Automatic` with a generic `"iPhone Developer"` identity, not a real team — iOS has never been built or run on a real device across any phase of this project, since development has been entirely on Windows with no Mac available. Building and signing for iOS requires a Mac and an active Apple Developer Program membership; neither is available in this environment. Xcode-side configuration (Info.plist entries, permissions, etc.) has been kept correct throughout, but the actual build/sign/TestFlight/App Store steps are unattempted and untested.

## Pre-launch checklist

Consolidated from every phase's own `KNOWN_ISSUES.md`/`REMAINING_RISKS.md` — nothing here is new; this is the single place to check all of it before real users see the app.

- [ ] **Decide the email-confirmation setting** (`docs/phase2/KNOWN_ISSUES.md` #1) — currently disabled on the live project as a dev-time convenience (every signup is auto-confirmed). This needs a deliberate decision before real user registration opens.
- [ ] **Replace or remove seeded placeholder content** — sample rows exist in `funds`, `event_categories`, `ministry_categories`, `growth_habits`, `dream_tags`, `bible_study_courses`/`bible_study_lessons`, plus demo posts/entries/testimonies in Prayer Wall, Dream Journal, and Testimony Tracker. Each phase's own `KNOWN_ISSUES.md` #1 documents exactly what's there.
- [ ] **No in-app admin authoring UI exists** for: funds, event categories, ministry categories, dream tags, growth habits, or Bible Study courses/lessons — all admin-write-capable via RLS, but SQL-only today. Not a blocker for launch, but worth knowing before assuming an admin can manage these from their phone.
- [ ] **FCM (push notifications) was mandated in the original tech stack but never wired up** — no `google-services.json`/`GoogleService-Info.plist` exists, no notification is sent anywhere in the app (every "no notification on X" note across `KNOWN_ISSUES.md` files stems from this one root gap).
- [ ] **No real Android release keystore** (see "Signing status" above) — required before any Play Store upload.
- [ ] **iOS has never been built** (see "Signing status" above) — required before any App Store submission or TestFlight distribution.
- [ ] **No `LICENSE` or privacy-policy document exists in this repository.** Both the Play Store and the App Store require a privacy policy URL at submission time, and this app collects and stores personal data (profiles, prayer requests, dream journal entries, testimonies, giving history) that a privacy policy needs to describe accurately. This needs to be drafted (with real legal input, not generated speculatively here) before either store submission.
- [ ] **No admin-facing visibility into `gifts`/`recurring_gifts`** — every write happens server-side via Stripe-triggered Edge Functions (correct, by design), but there is also no `admin_all`/admin-read policy on either table, so an admin cannot see the full giving ledger through the app or via any RLS-respecting client query — only their own gifts, same as any other member. If financial reconciliation/reporting is needed, this needs a deliberate, scoped policy addition (e.g., an admin-read policy, or a security-definer aggregate function that never exposes row-level `stripe_payment_intent_id`s to the client) — found during this phase's RLS audit, not fixed here since it's a new capability decision, not a hardening fix.
- [ ] **Dependencies are modestly behind latest** (`flutter pub outdated`) — nothing flagged as a known-CVE emergency, but a deliberate `flutter pub upgrade` pass (with a full re-test) is worth scheduling before a long-lived production release, rather than an app that's never updated its dependencies again after launch.
