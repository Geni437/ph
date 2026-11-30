import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `live_chat_messages` and `service_notes`. Throws raw
/// exceptions — never catches; the repository converts them to a `Failure`.
class LiveServiceRemoteDataSource {
  LiveServiceRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// The most recent messages of one service, oldest first, updated live
  /// through Supabase Realtime as people post.
  Stream<List<Map<String, dynamic>>> watchChatRows(String segmentId, {int limit = 200}) {
    return _client
        .from('live_chat_messages')
        .stream(primaryKey: ['id'])
        .eq('segment_id', segmentId)
        .order('created_at')
        .limit(limit);
  }

  /// The server fills in who posted, under what name and when.
  Future<void> insertChatMessage({required String segmentId, required String body}) {
    return _client.from('live_chat_messages').insert({'segment_id': segmentId, 'body': body});
  }

  Future<Map<String, dynamic>?> getNoteRowForSegment({required String userId, required String segmentId}) {
    return _client.from('service_notes').select().eq('user_id', userId).eq('segment_id', segmentId).maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getMyNoteRows(String userId) async {
    final rows = await _client
        .from('service_notes')
        .select()
        .eq('user_id', userId)
        .neq('note_text', '')
        .order('updated_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// One note per member per service, so saving again updates it.
  Future<Map<String, dynamic>> upsertNoteForSegment({
    required String userId,
    required String segmentId,
    required String title,
    required DateTime? serviceDate,
    required String noteText,
  }) {
    return _client
        .from('service_notes')
        .upsert({
          'user_id': userId,
          'segment_id': segmentId,
          'title': title,
          'service_date': serviceDate?.toUtc().toIso8601String(),
          'note_text': noteText,
        }, onConflict: 'user_id,segment_id')
        .select()
        .single();
  }

  Future<void> deleteNoteRow(String id) {
    return _client.from('service_notes').delete().eq('id', id);
  }
}
