# Phase 10 — Folder Structure

Only new/changed paths shown — everything from Phases 1–9 is unchanged except `app_router.dart`/`app_routes.dart` and one `church_hub` widget.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /dream-journal, /dream-journal/new,
│   │                                             #   /dream-journal/review, /dream-journal/:entryId
│   └── app_routes.dart                          # + dreamJournal, newDreamEntry,
│                                                 #   dreamJournalReview, dreamEntry(id)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Dream Journal" tile, the grid's 7th
│   └── dream_journal/                           # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── dream_mood.dart              # enum, not a freezed class
│       │   │   ├── dream_tag.dart
│       │   │   ├── dream_entry.dart              # member's own full view
│       │   │   └── admin_dream_entry.dart        # admin-facing view of a shared entry
│       │   └── repositories/dream_journal_repository.dart
│       ├── data/
│       │   ├── datasources/dream_journal_remote_datasource.dart
│       │   └── repositories/dream_journal_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── dream_tags_provider.dart
│           │   ├── my_dream_entries_provider.dart
│           │   ├── dream_entry_form_view_model.dart      # one-shot, backs create + edit
│           │   ├── delete_entry_view_model.dart          # family, by entryId
│           │   ├── shared_entries_for_review_provider.dart
│           │   └── interpretation_reply_view_model.dart  # family, by entryId
│           ├── widgets/
│           │   ├── dream_entry_tile.dart
│           │   ├── dream_entry_form.dart                 # includes the date picker
│           │   └── admin_dream_entry_tile.dart
│           └── screens/
│               ├── dream_journal_screen.dart
│               ├── dream_entry_form_screen.dart           # create/edit, existingEntry via `extra`
│               └── dream_review_screen.dart

supabase/migrations/
├── 00001–00020                                   # unchanged (Phases 1–9)
├── 00021_create_dream_journal_tables.sql         # NEW
└── 00022_dream_journal_rls_policies.sql          # NEW — the first "admin sees only if shared"
                                                   # policy shape in this codebase

test/features/dream_journal/                      # NEW — mirrors lib/features/dream_journal
├── fakes/fake_dream_journal_repository.dart
├── data/repositories/dream_journal_repository_impl_test.dart
└── presentation/
    ├── providers/ (my_dream_entries, dream_entry_form_view_model, delete_entry_view_model,
    │               interpretation_reply_view_model)
    └── widgets/ (dream_entry_tile, dream_entry_form, admin_dream_entry_tile)

docs/phase10/                                     # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
