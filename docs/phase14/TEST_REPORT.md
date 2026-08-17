# Phase 14 — Test Report (Optimization, Security, Docs, Release)

## Static analysis

```
flutter analyze
No issues found!
```
Clean under the same `very_good_analysis` configuration as Phases 1–12. Unsurprising — no `lib/**` file was touched this phase.

## Automated tests

```
flutter test
...
All tests passed!
```
**367/367 passing** — identical to Phase 12's count, zero regressions, as expected since no application code changed this phase (only a database migration, git initialization, and documentation).

## Database verification

1. **Migration `00028` applied for real** via the Management API SQL endpoint, recorded into `supabase_migrations.schema_migrations`.
2. **All 27 target foreign-key columns confirmed indexed** — verified by fetching `pg_indexes`/`information_schema.table_constraints` as raw JSON and comparing leftmost-index-column-vs-foreign-key-column locally in JS (a first attempt to do the same comparison as a single SQL query using `regexp_matches` silently returned zero matches for every row, including ones with an obvious guaranteed index — see `BUGS_FIXED.md` — abandoned in favor of the working approach rather than continuing to debug string-escaping through the Management API's JSON transport).
3. **`gifts`/`recurring_gifts` cross-account isolation live-verified for the first time** — a real throwaway account's direct query for another real account's rows (filtering explicitly by that other account's `user_id`) on both tables returned `[]`. This closes Phase 4's own `REMAINING_RISKS.md` #6, which had explicitly flagged this exact check as never having been performed with a second real session. The throwaway account was deleted afterward, confirmed `remaining: 0`.
4. **RLS enablement confirmed across all 30 public tables** (`pg_class.relrowsecurity = true` everywhere) and every table has at least one policy (`pg_policies` group-by-count, none at zero) — no table is exposed without RLS or with RLS enabled but zero policies.
5. **A full `pg_policies` dump was cross-referenced against every phase's own `docs/phaseN/DATABASE_SCHEMA.md`** — every deliberately-asymmetric table (`growth_habit_logs`, `bible_study_lesson_progress`, `dream_entries`, `testimonies`, `event_rsvps`) matches its own documented design exactly. One genuine, previously-unflagged finding surfaced (`gifts`/`recurring_gifts` have no admin-read policy at all) — see `KNOWN_ISSUES.md`.

## Version control

```
git init
git add -A   # 760 files, env/dev.json correctly excluded, confirmed via git check-ignore
git commit -m "Initial commit: Awaken City Church app, Phases 1-12 complete"
git log --oneline
c4e1157 Initial commit: Awaken City Church app, Phases 1-12 complete
```
Working tree clean immediately after the commit. `.claude/` added to `.gitignore` before staging (harness-local state, not project source) — confirmed absent from the commit.

## Release build

```
flutter build apk --release --dart-define-from-file=env/dev.json
...
√ Built build\app\outputs\flutter-apk\app-release.apk (68.5MB)
```
Succeeded end-to-end, including font tree-shaking (both icon fonts reduced >99%) — confirming the release build pipeline itself works, even though the output is debug-signed today (see `docs/DEPLOYMENT.md` — a deliberate deferral, not a defect).

## Not covered (documented, not silently skipped)

- **The release APK was not installed/run on the connected device this session** — the device disconnected during the ~16-minute release build (it had been at 19% battery earlier in the session) and did not reconnect afterward despite an `adb kill-server`/`start-server` retry. The build's own success (a valid, correctly-sized APK with tree-shaking applied) is strong evidence the release pipeline works; only the final "install and launch on real hardware" step specifically wasn't captured for this particular build. Debug builds were extensively verified on this same device across Phases 11 and 12 earlier in this session, so the app's on-device behavior in general is not in question — only this specific release-mode artifact.
- **The `/security-review` skill never actually ran** (see `KNOWN_ISSUES.md` #2) — blocked by the lack of a git remote, not attempted around via a workaround that would leave a misleading repo state.
- **iOS was not built or verified**, same as every phase so far — no Mac available in this environment.
