import 'package:supabase_flutter/supabase_flutter.dart';

typedef GoingCount = ({int going, int guests});

/// Raw Supabase access for events. Throws; the repository maps errors to
/// failures.
class EventsRemoteDataSource {
  EventsRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Published events starting on or after [since] (row-level security
  /// hides drafts from members anyway).
  Future<List<Map<String, dynamic>>> publishedRows({required DateTime since}) async {
    final rows = await _client
        .from('events')
        .select()
        .eq('is_published', true)
        .gte('starts_at', since.toUtc().toIso8601String())
        .order('starts_at');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> eventRow(String id) =>
      _client.from('events').select().eq('id', id).maybeSingle();

  Future<Map<String, GoingCount>> goingCounts(List<String> ids) async {
    if (ids.isEmpty) return {};
    final rows = await _client.rpc<List<dynamic>>('event_going_counts', params: {'p_ids': ids});
    return {
      for (final r in List<Map<String, dynamic>>.from(rows))
        r['event_id'] as String: (going: (r['going'] as num).toInt(), guests: (r['guests'] as num).toInt()),
    };
  }

  Future<Map<String, dynamic>?> myRsvpRow(String eventId, String userId) => _client
      .from('event_rsvps')
      .select()
      .eq('event_id', eventId)
      .eq('user_id', userId)
      .maybeSingle();

  Future<List<String>> myGoingEventIds(String userId) async {
    final rows = await _client.from('event_rsvps').select('event_id').eq('user_id', userId).eq('status', 'going');
    return [for (final r in rows) r['event_id'] as String];
  }

  Future<void> upsertRsvp(Map<String, dynamic> row) =>
      _client.from('event_rsvps').upsert(row, onConflict: 'event_id,user_id');

  // Staff
  Future<List<Map<String, dynamic>>> allEventRows() async {
    final rows = await _client
        .from('events')
        .select('*, event_rsvps(status, guest_count, attended)')
        .order('starts_at', ascending: false)
        .limit(500);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertEvent(Map<String, dynamic> row) => _client.from('events').insert(row);

  Future<void> updateEvent(String id, Map<String, dynamic> row) => _client.from('events').update(row).eq('id', id);

  Future<void> deleteEvent(String id) => _client.from('events').delete().eq('id', id);

  Future<List<Map<String, dynamic>>> attendeeRows(String eventId) async {
    final rows = await _client.rpc<List<dynamic>>('admin_event_attendees', params: {'p_event_id': eventId});
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateRsvp(String rsvpId, Map<String, dynamic> row) =>
      _client.from('event_rsvps').update(row).eq('id', rsvpId);
}
