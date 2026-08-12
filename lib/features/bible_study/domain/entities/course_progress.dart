import 'package:freezed_annotation/freezed_annotation.dart';

import 'bible_study_course.dart';

part 'course_progress.freezed.dart';

/// The presentation-ready combination of one course with the signed-in
/// member's own completion data — built client-side from
/// `bibleStudyCoursesProvider`, `bibleStudyLessonsProvider`, and
/// `myCompletedLessonIdsProvider`, the same "derive from already-fetched
/// lists" shape `HabitProgress` uses, rather than a bespoke joined query.
@freezed
sealed class CourseProgress with _$CourseProgress {
  const factory CourseProgress({
    required BibleStudyCourse course,
    required int totalLessons,
    required int completedLessons,
  }) = _CourseProgress;
}
