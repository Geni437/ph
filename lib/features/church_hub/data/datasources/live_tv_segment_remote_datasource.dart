import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `live_tv_segments`. Throws raw exceptions — never
/// catches; the repository converts them to a `Failure`.
class LiveTvSegmentRemoteDataSource {
  LiveTvSegmentRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getSegmentRows() async {
    // Live segment(s) first, then archived newest-first — the same
    // ordering the table's own index is built for.
    final rows = await _client
        .from('live_tv_segments')
        .select()
        .order('is_live', ascending: false)
        .order('started_at', ascending: false, nullsFirst: false)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Only one segment is ever live at a time — archives whatever
  /// currently is before the caller inserts the new one.
  Future<void> archiveAnyLiveSegments() {
    return _client
        .from('live_tv_segments')
        .update({'is_live': false, 'ended_at': DateTime.now().toUtc().toIso8601String()})
        .eq('is_live', true);
  }

  Future<void> insertLiveSegment(Map<String, dynamic> data) {
    return _client.from('live_tv_segments').insert({
      ...data,
      'is_live': true,
      'started_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> archiveSegmentRow(String segmentId) {
    return _client
        .from('live_tv_segments')
        .update({'is_live': false, 'ended_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', segmentId);
  }

  Future<void> deleteSegmentRow(String segmentId) {
    return _client.from('live_tv_segments').delete().eq('id', segmentId);
  }
}
