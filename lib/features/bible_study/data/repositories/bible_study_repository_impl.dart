import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/bible_study_course.dart';
import '../../domain/entities/bible_study_lesson.dart';
import '../../domain/repositories/bible_study_repository.dart';
import '../datasources/bible_study_remote_datasource.dart';

part 'bible_study_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class BibleStudyRepositoryImpl implements BibleStudyRepository {
  BibleStudyRepositoryImpl(this._dataSource);

  final BibleStudyRemoteDataSource? _dataSource;

  @override
  Future<Result<List<BibleStudyCourse>>> getCourses() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getCourseRows();
      return Result.success(rows.map(_courseFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<BibleStudyLesson>>> getLessons() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getLessonRows();
      return Result.success(rows.map(_lessonFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Set<String>>> getMyCompletedLessonIds(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyCompletionRows(userId);
      return Result.success(
        rows.map((row) => row['lesson_id'] as String).toSet(),
      );
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> setLessonCompleted({
    required String userId,
    required String lessonId,
    required bool completed,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      if (completed) {
        await ds.insertCompletion(userId: userId, lessonId: lessonId);
      } else {
        await ds.deleteCompletion(userId: userId, lessonId: lessonId);
      }
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<BibleStudyCourse>> createCourse(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final row = await ds.insertCourse(data);
      return Result.success(_courseFromRow(row));
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateCourse(
    String courseId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateCourseRow(courseId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteCourse(String courseId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteCourseRow(courseId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createLesson(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertLesson(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateLesson(
    String lessonId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateLessonRow(lessonId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteLesson(String lessonId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteLessonRow(lessonId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  BibleStudyCourse _courseFromRow(Map<String, dynamic> row) {
    return BibleStudyCourse(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String?,
      imageUrl: row['image_url'] as String?,
      sortOrder: row['sort_order'] as int? ?? 0,
      isPublished: row['is_published'] as bool? ?? false,
    );
  }

  BibleStudyLesson _lessonFromRow(Map<String, dynamic> row) {
    return BibleStudyLesson(
      id: row['id'] as String,
      courseId: row['course_id'] as String,
      title: row['title'] as String,
      body: row['body'] as String,
      sortOrder: row['sort_order'] as int,
      scriptureReference: row['scripture_reference'] as String?,
    );
  }
}

@riverpod
BibleStudyRepository bibleStudyRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return BibleStudyRepositoryImpl(
    client == null ? null : BibleStudyRemoteDataSource(client),
  );
}
