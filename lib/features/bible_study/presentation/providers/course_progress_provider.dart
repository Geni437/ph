import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/course_progress.dart';
import 'bible_study_courses_provider.dart';
import 'bible_study_lessons_provider.dart';
import 'my_completed_lesson_ids_provider.dart';

part 'course_progress_provider.g.dart';

/// Pure derived provider — combines the three already-fetched lists
/// into one per-course view, the same "derive from already-fetched
/// lists" shape `habitProgressProvider` uses rather than a bespoke
/// joined query.
@riverpod
List<CourseProgress> courseProgress(Ref ref) {
  final courses = ref.watch(bibleStudyCoursesProvider).value ?? const [];
  final lessons = ref.watch(bibleStudyLessonsProvider).value ?? const [];
  final completedIds = ref.watch(myCompletedLessonIdsProvider).value ?? const {};

  return courses.map((course) {
    final courseLessons = lessons.where(
      (lesson) => lesson.courseId == course.id,
    );
    final int completedCount = courseLessons
        .where((lesson) => completedIds.contains(lesson.id))
        .length;
    return CourseProgress(
      course: course,
      totalLessons: courseLessons.length,
      completedLessons: completedCount,
    );
  }).toList();
}
