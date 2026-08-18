import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';

/// Everything the Devotional/Scripture step screens need, passed via
/// go_router `extra` from `CourseLessonsScreen` — which already has
/// all of it in memory, the same "no second fetch" reasoning
/// `DreamEntryFormScreen` uses for its own `extra`.
class LessonStepArgs {
  const LessonStepArgs({
    required this.course,
    required this.lesson,
    required this.dayNumber,
    required this.totalDays,
  });

  final BibleStudyCourse course;
  final BibleStudyLesson lesson;
  final int dayNumber;
  final int totalDays;
}
