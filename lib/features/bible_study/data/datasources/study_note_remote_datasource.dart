import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `study_notes`. Throws raw exceptions — never
/// catches; the repository converts them to a `Failure`.
class StudyNoteRemoteDataSource {
  StudyNoteRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getMyNoteRows(String userId) async {
    final rows = await _client
        .from('study_notes')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getLessonNoteRows({
    required String userId,
    required String lessonId,
  }) async {
    final rows = await _client
        .from('study_notes')
        .select()
        .eq('user_id', userId)
        .eq('lesson_id', lessonId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getVerseNoteRows({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) async {
    final rows = await _client
        .from('study_notes')
        .select()
        .eq('user_id', userId)
        .eq('book', book)
        .eq('chapter', chapter)
        .eq('verse', verse)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertLessonNote({
    required String userId,
    required String lessonId,
    required String noteText,
  }) {
    return _client.from('study_notes').insert({
      'user_id': userId,
      'lesson_id': lessonId,
      'note_text': noteText,
    });
  }

  Future<void> insertVerseNote({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required String noteText,
  }) {
    return _client.from('study_notes').insert({
      'user_id': userId,
      'book': book,
      'chapter': chapter,
      'verse': verse,
      'note_text': noteText,
    });
  }

  Future<void> deleteNoteRow(String id) {
    return _client.from('study_notes').delete().eq('id', id);
  }
}
