# Phase 14 — Folder Structure

Only new/changed paths shown. No new `lib/features/` directory this phase — this phase is cross-cutting hardening/docs, not a new feature.

```
.git/                                                          # NEW — this project's first version-control history
.gitignore                                                      # + .claude/ (harness-local state, not project source)

README.md                                                       # REWRITTEN — correct name/phase-count, points at DEPLOYMENT.md

supabase/migrations/
├── 00001–00027                                                # unchanged (Phases 1–12)
└── 00028_add_performance_indexes.sql                          # NEW — 27 missing foreign-key indexes

docs/
├── DEPLOYMENT.md                                              # NEW — environment setup, migration workaround,
│                                                               #   build/signing status, pre-launch checklist
└── phase14/                                                    # NEW — this deliverable set
    ├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
    ├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```

No changes to `lib/**` or `test/**` this phase — the index migration needed no application-code changes (no query shape changed), and no application-level bugs were found to fix.
