import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the Church Hub tables. Throws raw exceptions — never
/// catches; the repository is responsible for converting them to a
/// `Failure`.
class ChurchHubRemoteDataSource {
  ChurchHubRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>?> getDailyContentRow(String kind) {
    final today = DateTime.now();
    final dateOnly =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    return _client
        .from('daily_content')
        .select()
        .eq('kind', kind)
        .eq('content_date', dateOnly)
        .maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getAnnouncementRows() async {
    final rows = await _client
        .from('announcements')
        .select()
        .or('expires_at.is.null,expires_at.gt.${DateTime.now().toUtc().toIso8601String()}')
        .order('is_pinned', ascending: false)
        .order('published_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getServiceTimeRows() async {
    final rows = await _client
        .from('service_times')
        .select()
        .eq('is_active', true)
        .order('day_of_week')
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getUpcomingEventRows() async {
    final rows = await _client
        .from('events')
        .select()
        .gte('starts_at', DateTime.now().toUtc().toIso8601String())
        .order('starts_at')
        .limit(10);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> getFeaturedSermonRow() {
    return _client
        .from('sermons')
        .select()
        .eq('is_featured', true)
        .order('published_at', ascending: false)
        .limit(1)
        .maybeSingle();
  }

  Future<Map<String, dynamic>?> getPrayerFocusRow() {
    final today = DateTime.now();
    final dateOnly =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    return _client
        .from('prayer_focus')
        .select()
        .lte('week_start', dateOnly)
        .order('week_start', ascending: false)
        .limit(1)
        .maybeSingle();
  }

  Future<Map<String, dynamic>> getLiveStreamStatusRow() {
    return _client
        .from('live_stream_status')
        .select()
        .order('updated_at', ascending: false)
        .limit(1)
        .single();
  }
}
