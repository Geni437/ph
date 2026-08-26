import '../../../../core/error/result.dart';
import '../entities/bible_study_course.dart';
import '../entities/bible_study_lesson.dart';

/// One repository — checking off a lesson is still just reads/writes on
/// small tables, no external service involved, the same shape every
/// prior phase's repository used.
abstract class BibleStudyRepository {
  /// The shared, admin-managed course catalog.
  Future<Result<List<BibleStudyCourse>>> getCourses();

  /// Every lesson across every course, ordered by course then
  /// `sortOrder` — one fetch, the same "avoids one query per parent"
  /// reasoning `GrowthTrackerRepository.getMyLogDates` used.
  Future<Result<List<BibleStudyLesson>>> getLessons();

  /// The signed-in member's own completed lesson ids, across all courses.
  Future<Result<Set<String>>> getMyCompletedLessonIds(String userId);

  /// Inserts a completion row if [completed], deletes it if not — a
  /// toggle, not a status field, the same shape
  /// `GrowthTrackerRepository.setCheckedIn` uses.
  Future<Result<void>> setLessonCompleted({
    required String userId,
    required String lessonId,
    required bool completed,
  });

  /// Admin authoring. Returns the created row (unlike every other
  /// create here) so the caller can navigate straight into authoring
  /// its days without a second fetch.
  Future<Result<BibleStudyCourse>> createCourse(Map<String, dynamic> data);

  Future<Result<void>> updateCourse(String courseId, Map<String, dynamic> data);

  Future<Result<void>> deleteCourse(String courseId);

  Future<Result<void>> createLesson(Map<String, dynamic> data);

  Future<Result<void>> updateLesson(String lessonId, Map<String, dynamic> data);

  Future<Result<void>> deleteLesson(String lessonId);
}
