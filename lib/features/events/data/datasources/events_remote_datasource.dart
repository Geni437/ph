import 'package:supabase_flutter/supabase_flutter.dart';

const String _eventSelectWithCategory = '*, event_categories(name)';

/// Thin wrapper over the events/event_categories/event_rsvps tables.
/// Throws raw exceptions — never catches; the repository is responsible
/// for converting them to a `Failure`.
class EventsRemoteDataSource {
  EventsRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getEventRows() async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final rows = await _client
        .from('events')
        .select(_eventSelectWithCategory)
        .gte('starts_at', nowIso)
        .order('starts_at');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>> getEventRow(String eventId) {
    return _client
        .from('events')
        .select(_eventSelectWithCategory)
        .eq('id', eventId)
        .single();
  }

  Future<List<Map<String, dynamic>>> getEventCategoryRows() async {
    final rows = await _client
        .from('event_categories')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> getMyRsvpRow({
    required String userId,
    required String eventId,
  }) {
    return _client
        .from('event_rsvps')
        .select()
        .eq('user_id', userId)
        .eq('event_id', eventId)
        .maybeSingle();
  }

  /// All of the user's `going` RSVPs, joined with their event. Not
  /// date-filtered server-side — the repository filters/sorts to
  /// "upcoming" client-side, the same acceptable-at-this-scale simplicity
  /// this codebase already leans on for other short personal lists.
  Future<List<Map<String, dynamic>>> getMyGoingRsvpRows(String userId) async {
    final rows = await _client
        .from('event_rsvps')
        .select('events!inner($_eventSelectWithCategory)')
        .eq('user_id', userId)
        .eq('status', 'going');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsertRsvp({
    required String userId,
    required String eventId,
    required String status,
    required int guestCount,
  }) {
    return _client.from('event_rsvps').upsert({
      'user_id': userId,
      'event_id': eventId,
      'status': status,
      'guest_count': guestCount,
    }, onConflict: 'event_id,user_id');
  }

  /// Every event regardless of date, newest-starting first — unlike
  /// [getEventRows], which only returns *upcoming* ones for the member
  /// feed, an admin needs to see/edit past events too.
  Future<List<Map<String, dynamic>>> getAllEventRows() async {
    final rows = await _client
        .from('events')
        .select(_eventSelectWithCategory)
        .order('starts_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertEvent(Map<String, dynamic> data) {
    return _client.from('events').insert(data);
  }

  Future<void> updateEventRow(String eventId, Map<String, dynamic> data) {
    return _client.from('events').update(data).eq('id', eventId);
  }

  Future<void> deleteEventRow(String eventId) {
    return _client.from('events').delete().eq('id', eventId);
  }
}
