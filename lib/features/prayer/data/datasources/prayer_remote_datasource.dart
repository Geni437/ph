import 'package:supabase_flutter/supabase_flutter.dart';

/// Raw Supabase access for prayer requests. Throws; the repository maps
/// errors to failures.
class PrayerRemoteDataSource {
  PrayerRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<void> insertRequest(Map<String, dynamic> row) => _client.from('prayer_requests').insert(row);

  Future<List<Map<String, dynamic>>> myRequestRows(String userId) async {
    final rows = await _client
        .from('prayer_requests')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// How many rows were deleted: 0 when the request was already answered
  /// (row-level security only lets a member withdraw a pending one).
  Future<int> deleteRequest(String id) async {
    final rows = await _client.from('prayer_requests').delete().eq('id', id).select('id');
    return rows.length;
  }

  Future<List<Map<String, dynamic>>> wallRows({required int limit, required DateTime? before}) async {
    final rows = await _client.rpc<List<dynamic>>(
      'prayer_wall',
      params: {'p_limit': limit, 'p_before': before?.toUtc().toIso8601String()},
    );
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertPrayer(String requestId, String userId) =>
      _client.from('prayer_request_prayers').insert({'request_id': requestId, 'user_id': userId});

  Future<void> deletePrayer(String requestId, String userId) =>
      _client.from('prayer_request_prayers').delete().eq('request_id', requestId).eq('user_id', userId);

  Future<List<Map<String, dynamic>>> allRequestRows() async {
    final rows = await _client
        .from('prayer_requests')
        .select('*, asker:profiles!prayer_requests_user_id_fkey(display_name, phone)')
        .order('created_at', ascending: false)
        .limit(500);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Request id → how many members prayed (only requests the caller may see).
  Future<Map<String, int>> prayedCounts(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final rows = await _client.rpc<List<dynamic>>('prayer_request_counts', params: {'p_ids': ids});
    return {
      for (final Object? r in rows)
        (r! as Map<String, dynamic>)['request_id'] as String: ((r as Map<String, dynamic>)['prayed_count'] as num)
            .toInt(),
    };
  }

  Future<void> updateRequest(String id, Map<String, dynamic> changes) =>
      _client.from('prayer_requests').update(changes).eq('id', id);
}
