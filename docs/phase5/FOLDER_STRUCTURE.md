# Phase 5 — Folder Structure

Only new/changed paths shown — everything from Phases 1–4 is unchanged except `app_router.dart`/`app_routes.dart` and three `church_hub` widgets.

```
lib/
├── core/routing/
│   ├── app_router.dart                       # + /events, /events/my, /events/:eventId
│   └── app_routes.dart                        # + events, myEvents, eventDetail(id)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   ├── navigation_cards_grid.dart          # "Events" tile wired to /events
│   │   ├── quick_actions_row.dart              # "Events" tile wired to /events
│   │   └── upcoming_events_section.dart        # rows now tappable -> /events/:id
│   └── events/                                 # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── event.dart
│       │   │   ├── event_category.dart
│       │   │   └── event_rsvp.dart             # EventRsvp + RsvpStatus
│       │   └── repositories/events_repository.dart
│       ├── data/
│       │   ├── datasources/events_remote_datasource.dart
│       │   └── repositories/events_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── state/events_filter_state.dart
│           ├── providers/
│           │   ├── event_categories_provider.dart
│           │   ├── events_provider.dart
│           │   ├── event_detail_provider.dart   # family, by eventId
│           │   ├── my_rsvp_provider.dart        # family, by eventId
│           │   ├── my_upcoming_events_provider.dart
│           │   ├── events_filter_provider.dart  # EventsFilter notifier + filteredEventsProvider
│           │   └── rsvp_view_model.dart         # family, by eventId
│           ├── utils/event_formatting.dart      # hand-rolled date/time formatting
│           ├── widgets/
│           │   ├── event_card.dart
│           │   ├── event_category_chips.dart
│           │   └── rsvp_button.dart
│           └── screens/
│               ├── events_screen.dart
│               ├── event_detail_screen.dart
│               └── my_events_screen.dart

supabase/migrations/
├── 00001–00010                                 # unchanged (Phases 1–4)
├── 00011_create_events_tables.sql              # NEW
└── 00012_events_rls_policies.sql               # NEW

test/features/events/                           # NEW — mirrors lib/features/events
├── fakes/fake_events_repository.dart
├── data/repositories/events_repository_impl_test.dart
└── presentation/
    ├── providers/ (event_categories, events_filter, rsvp_view_model)
    └── widgets/ (event_card, event_category_chips, rsvp_button)

docs/phase5/                                    # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```
