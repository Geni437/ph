import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the `bible_study_courses`/`bible_study_lessons`/
/// `bible_study_lesson_progress` tables. Throws raw exceptions — never
/// catches; the repository is responsible for converting them to a
/// `Failure`.
class BibleStudyRemoteDataSource {
  BibleStudyRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getCourseRows() async {
    final rows = await _client
        .from('bible_study_courses')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getLessonRows() async {
    final rows = await _client
        .from('bible_study_lessons')
        .select()
        .order('course_id')
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getMyCompletionRows(String userId) async {
    final rows = await _client
        .from('bible_study_lesson_progress')
        .select('lesson_id')
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Upserts rather than inserts — revisiting an already-completed day
  /// and tapping Continue again hits the same `(lesson_id, user_id)` row
  /// the unique constraint protects, which a plain insert would reject
  /// as a conflict instead of treating as the harmless no-op it is.
  Future<void> insertCompletion({
    required String userId,
    required String lessonId,
  }) {
    return _client
        .from('bible_study_lesson_progress')
        .upsert({
          'user_id': userId,
          'lesson_id': lessonId,
        }, onConflict: 'lesson_id,user_id');
  }

  Future<void> deleteCompletion({
    required String userId,
    required String lessonId,
  }) {
    return _client
        .from('bible_study_lesson_progress')
        .delete()
        .eq('user_id', userId)
        .eq('lesson_id', lessonId);
  }

  Future<Map<String, dynamic>> insertCourse(Map<String, dynamic> data) {
    return _client.from('bible_study_courses').insert(data).select().single();
  }

  Future<void> updateCourseRow(String courseId, Map<String, dynamic> data) {
    return _client.from('bible_study_courses').update(data).eq('id', courseId);
  }

  Future<void> deleteCourseRow(String courseId) {
    return _client.from('bible_study_courses').delete().eq('id', courseId);
  }

  Future<void> insertLesson(Map<String, dynamic> data) {
    return _client.from('bible_study_lessons').insert(data);
  }

  Future<void> updateLessonRow(String lessonId, Map<String, dynamic> data) {
    return _client.from('bible_study_lessons').update(data).eq('id', lessonId);
  }

  Future<void> deleteLessonRow(String lessonId) {
    return _client.from('bible_study_lessons').delete().eq('id', lessonId);
  }
}
