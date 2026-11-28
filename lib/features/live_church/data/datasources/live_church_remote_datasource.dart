import 'package:supabase_flutter/supabase_flutter.dart';

const String _sermonSelectWithCategory = '*, categories(name)';

/// Thin wrapper over the sermons/categories/bookmarks/progress tables.
/// Throws raw exceptions — never catches; the repository is responsible
/// for converting them to a `Failure`.
class LiveChurchRemoteDataSource {
  LiveChurchRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getSermonRows() async {
    final rows = await _client
        .from('sermons')
        .select(_sermonSelectWithCategory)
        .order('published_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>> getSermonRow(String sermonId) {
    return _client
        .from('sermons')
        .select(_sermonSelectWithCategory)
        .eq('id', sermonId)
        .single();
  }

  Future<List<Map<String, dynamic>>> getCategoryRows() async {
    final rows = await _client
        .from('categories')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getPlaybackHistoryRows(
    String userId,
  ) async {
    final rows = await _client
        .from('sermon_playback_progress')
        .select('*, sermons($_sermonSelectWithCategory)')
        .eq('user_id', userId)
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsertPlaybackProgress({
    required String userId,
    required String sermonId,
    required int positionSeconds,
    int? durationSeconds,
  }) {
    return _client.from('sermon_playback_progress').upsert({
      'user_id': userId,
      'sermon_id': sermonId,
      'position_seconds': positionSeconds,
      'duration_seconds': durationSeconds,
    }, onConflict: 'user_id,sermon_id');
  }

  Future<List<Map<String, dynamic>>> getBookmarkedSermonRows(
    String userId,
  ) async {
    final rows = await _client
        .from('sermon_bookmarks')
        .select('sermons($_sermonSelectWithCategory)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertBookmark({
    required String userId,
    required String sermonId,
  }) {
    return _client.from('sermon_bookmarks').insert({
      'user_id': userId,
      'sermon_id': sermonId,
    });
  }

  Future<void> deleteBookmark({
    required String userId,
    required String sermonId,
  }) {
    return _client
        .from('sermon_bookmarks')
        .delete()
        .eq('user_id', userId)
        .eq('sermon_id', sermonId);
  }

  Future<void> insertSermon(Map<String, dynamic> data) {
    return _client.from('sermons').insert(data);
  }

  Future<void> updateSermonRow(String sermonId, Map<String, dynamic> data) {
    return _client.from('sermons').update(data).eq('id', sermonId);
  }

  Future<void> deleteSermonRow(String sermonId) {
    return _client.from('sermons').delete().eq('id', sermonId);
  }

  Future<void> incrementViewCount(String sermonId) {
    return _client.rpc<void>(
      'increment_sermon_view_count',
      params: {'p_sermon_id': sermonId},
    );
  }
}
