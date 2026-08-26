import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_course.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';
import 'package:kingdom_platform/features/bible_study/domain/repositories/bible_study_repository.dart';

const BibleStudyCourse testCourse = BibleStudyCourse(
  id: 'c1',
  title: 'Foundations of Faith',
  description: 'A short introduction to the core beliefs.',
);

const BibleStudyLesson testLesson1 = BibleStudyLesson(
  id: 'l1',
  courseId: 'c1',
  title: 'Who Is God?',
  body: 'God is the eternal Creator.',
  sortOrder: 0,
  scriptureReference: 'Genesis 1:1',
);

const BibleStudyLesson testLesson2 = BibleStudyLesson(
  id: 'l2',
  courseId: 'c1',
  title: 'The Gospel',
  body: 'The gospel is the good news.',
  sortOrder: 1,
);

/// Hand-written test double — same pattern as
/// `FakeGrowthTrackerRepository`.
class FakeBibleStudyRepository implements BibleStudyRepository {
  FakeBibleStudyRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<BibleStudyCourse> coursesToReturn = [testCourse];
  List<BibleStudyLesson> lessonsToReturn = [testLesson1, testLesson2];
  Set<String> completedIdsToReturn = {};
  ({String userId, String lessonId, bool completed})? lastCompletionArgs;
  ({String? id, Map<String, dynamic> data})? lastCourseSaveArgs;
  ({String? id, Map<String, dynamic> data})? lastLessonSaveArgs;
  String? lastDeletedCourseId;
  String? lastDeletedLessonId;

  @override
  Future<Result<List<BibleStudyCourse>>> getCourses() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(coursesToReturn);
  }

  @override
  Future<Result<List<BibleStudyLesson>>> getLessons() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(lessonsToReturn);
  }

  @override
  Future<Result<Set<String>>> getMyCompletedLessonIds(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(completedIdsToReturn);
  }

  @override
  Future<Result<void>> setLessonCompleted({
    required String userId,
    required String lessonId,
    required bool completed,
  }) async {
    lastCompletionArgs = (
      userId: userId,
      lessonId: lessonId,
      completed: completed,
    );
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    if (completed) {
      completedIdsToReturn = {...completedIdsToReturn, lessonId};
    } else {
      completedIdsToReturn = completedIdsToReturn
          .where((id) => id != lessonId)
          .toSet();
    }
    return const Result.success(null);
  }

  BibleStudyCourse? courseToReturnOnCreate;

  @override
  Future<Result<BibleStudyCourse>> createCourse(Map<String, dynamic> data) async {
    lastCourseSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(
      courseToReturnOnCreate ??
          BibleStudyCourse(
            id: 'new-course-id',
            title: data['title'] as String,
            description: data['description'] as String?,
            sortOrder: data['sort_order'] as int? ?? 0,
            isPublished: data['is_published'] as bool? ?? false,
          ),
    );
  }

  @override
  Future<Result<void>> updateCourse(
    String courseId,
    Map<String, dynamic> data,
  ) async {
    lastCourseSaveArgs = (id: courseId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteCourse(String courseId) async {
    lastDeletedCourseId = courseId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> createLesson(Map<String, dynamic> data) async {
    lastLessonSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateLesson(
    String lessonId,
    Map<String, dynamic> data,
  ) async {
    lastLessonSaveArgs = (id: lessonId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteLesson(String lessonId) async {
    lastDeletedLessonId = lessonId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
