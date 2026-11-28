import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `verse_highlights`. Throws raw exceptions — never
/// catches; the repository converts them to a `Failure`.
class VerseHighlightRemoteDataSource {
  VerseHighlightRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getHighlightRows({
    required String userId,
    required String book,
    required int chapter,
  }) async {
    final rows = await _client
        .from('verse_highlights')
        .select()
        .eq('user_id', userId)
        .eq('book', book)
        .eq('chapter', chapter);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsertHighlightRow({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
    required String color,
  }) {
    return _client
        .from('verse_highlights')
        .upsert({
          'user_id': userId,
          'book': book,
          'chapter': chapter,
          'verse': verse,
          'color': color,
        }, onConflict: 'user_id,book,chapter,verse');
  }

  Future<void> deleteHighlightRow({
    required String userId,
    required String book,
    required int chapter,
    required int verse,
  }) {
    return _client
        .from('verse_highlights')
        .delete()
        .eq('user_id', userId)
        .eq('book', book)
        .eq('chapter', chapter)
        .eq('verse', verse);
  }
}
