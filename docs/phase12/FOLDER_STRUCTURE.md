# Phase 12 — Folder Structure

Only new/changed paths shown — everything from Phases 1–11 is unchanged except `app_router.dart`/`app_routes.dart` and one `church_hub` widget.

```
lib/
├── core/routing/
│   ├── app_router.dart                          # + /bible-study, /bible-study/:courseId,
│   │                                             #   /bible-study/:courseId/:lessonId
│   └── app_routes.dart                          # + bibleStudy, bibleStudyCourse(id),
│                                                 #   bibleStudyLesson(courseId, lessonId)
├── features/
│   ├── church_hub/presentation/widgets/
│   │   └── navigation_cards_grid.dart           # "Bible Study" tile, the grid's 9th
│   └── bible_study/                             # NEW
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── bible_study_course.dart
│       │   │   ├── bible_study_lesson.dart
│       │   │   └── course_progress.dart          # pure derived, mirrors HabitProgress
│       │   └── repositories/bible_study_repository.dart
│       ├── data/
│       │   ├── datasources/bible_study_remote_datasource.dart
│       │   └── repositories/bible_study_repository_impl.dart  # + colocated provider
│       └── presentation/
│           ├── providers/
│           │   ├── bible_study_courses_provider.dart
│           │   ├── bible_study_lessons_provider.dart        # all lessons, all courses, one fetch
│           │   ├── my_completed_lesson_ids_provider.dart
│           │   ├── course_progress_provider.dart            # pure derived, non-async
│           │   └── lesson_completion_view_model.dart        # family — toggle, mirrors CheckInViewModel
│           ├── widgets/
│           │   ├── bible_study_course_tile.dart
│           │   └── bible_study_lesson_tile.dart
│           └── screens/
│               ├── bible_study_courses_screen.dart          # the dashboard tile's destination
│               ├── course_lessons_screen.dart                # course via `extra`, filters lessons client-side
│               └── lesson_detail_screen.dart                 # lesson via `extra`

supabase/migrations/
├── 00001–00025                                              # unchanged (Phases 1–11)
├── 00026_create_bible_study_tables.sql                      # NEW
└── 00027_bible_study_rls_policies.sql                       # NEW — reuses the no-admin-visibility
                                                                # shape growth_habit_logs established

test/features/bible_study/                                    # NEW — mirrors lib/features/bible_study
├── fakes/fake_bible_study_repository.dart
├── data/repositories/bible_study_repository_impl_test.dart
└── presentation/
    ├── providers/ (course_progress_provider_test.dart, lesson_completion_view_model_test.dart)
    └── widgets/ (bible_study_course_tile_test.dart, bible_study_lesson_tile_test.dart)

docs/phase12/                                                  # NEW — this deliverable set
├── ARCHITECTURE_SUMMARY.md, FOLDER_STRUCTURE.md, DATABASE_SCHEMA.md
├── TEST_REPORT.md, KNOWN_ISSUES.md, BUGS_FIXED.md, REMAINING_RISKS.md
```

No dedicated `bible_study_courses_provider_test.dart`/`bible_study_lessons_provider_test.dart`/`my_completed_lesson_ids_provider_test.dart` files — matching Growth Tracker's own precedent, where `growth_habits_provider`/`my_habit_log_dates_provider` are exercised indirectly through `habit_progress_provider_test.dart` rather than each getting its own dedicated `AsyncData`/`AsyncError` test file.
