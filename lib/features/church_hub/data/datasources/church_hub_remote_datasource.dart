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

  /// Every announcement regardless of expiry, newest-published first —
  /// unlike [getAnnouncementRows], which only returns currently-live ones
  /// for the member feed, an admin needs to see/edit expired ones too.
  Future<List<Map<String, dynamic>>> getAllAnnouncementRows() async {
    final rows = await _client
        .from('announcements')
        .select()
        .order('is_pinned', ascending: false)
        .order('published_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertAnnouncement(Map<String, dynamic> data) {
    return _client.from('announcements').insert(data);
  }

  Future<void> updateAnnouncementRow(
    String announcementId,
    Map<String, dynamic> data,
  ) {
    return _client.from('announcements').update(data).eq('id', announcementId);
  }

  Future<void> deleteAnnouncementRow(String announcementId) {
    return _client.from('announcements').delete().eq('id', announcementId);
  }

  /// Every daily-content entry (both verse and declaration), regardless
  /// of date — unlike [getDailyContentRow], which only returns *today's*
  /// entry of one kind for the member dashboard, an admin needs to
  /// browse/edit past and future-dated entries too.
  Future<List<Map<String, dynamic>>> getAllDailyContentRows() async {
    final rows = await _client
        .from('daily_content')
        .select()
        .order('content_date', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertDailyContent(Map<String, dynamic> data) {
    return _client.from('daily_content').insert(data);
  }

  Future<void> updateDailyContentRow(String id, Map<String, dynamic> data) {
    return _client.from('daily_content').update(data).eq('id', id);
  }

  Future<void> deleteDailyContentRow(String id) {
    return _client.from('daily_content').delete().eq('id', id);
  }

  /// Every weekly prayer focus regardless of week — unlike
  /// [getPrayerFocusRow], which only returns the current week's for the
  /// member dashboard.
  Future<List<Map<String, dynamic>>> getAllPrayerFocusRows() async {
    final rows = await _client
        .from('prayer_focus')
        .select()
        .order('week_start', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertPrayerFocus(Map<String, dynamic> data) {
    return _client.from('prayer_focus').insert(data);
  }

  Future<void> updatePrayerFocusRow(String id, Map<String, dynamic> data) {
    return _client.from('prayer_focus').update(data).eq('id', id);
  }

  Future<void> deletePrayerFocusRow(String id) {
    return _client.from('prayer_focus').delete().eq('id', id);
  }

  /// Every service time regardless of active state — unlike
  /// [getServiceTimeRows], which only returns active ones for the member
  /// dashboard, an admin needs to see/reactivate inactive ones too.
  Future<List<Map<String, dynamic>>> getAllServiceTimeRows() async {
    final rows = await _client
        .from('service_times')
        .select()
        .order('day_of_week')
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertServiceTime(Map<String, dynamic> data) {
    return _client.from('service_times').insert(data);
  }

  Future<void> updateServiceTimeRow(String id, Map<String, dynamic> data) {
    return _client.from('service_times').update(data).eq('id', id);
  }

  Future<void> deleteServiceTimeRow(String id) {
    return _client.from('service_times').delete().eq('id', id);
  }

  Future<List<Map<String, dynamic>>> getLiveTvProgramRows() async {
    final rows = await _client
        .from('live_tv_programs')
        .select()
        .eq('is_active', true)
        .order('day_of_week')
        .order('start_time');
    return List<Map<String, dynamic>>.from(rows);
  }

  /// Every program slot regardless of active state — unlike
  /// [getLiveTvProgramRows], which only returns active ones for the
  /// member-facing program guide.
  Future<List<Map<String, dynamic>>> getAllLiveTvProgramRows() async {
    final rows = await _client
        .from('live_tv_programs')
        .select()
        .order('day_of_week')
        .order('start_time');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertLiveTvProgram(Map<String, dynamic> data) {
    return _client.from('live_tv_programs').insert(data);
  }

  Future<void> updateLiveTvProgramRow(String id, Map<String, dynamic> data) {
    return _client.from('live_tv_programs').update(data).eq('id', id);
  }

  Future<void> deleteLiveTvProgramRow(String id) {
    return _client.from('live_tv_programs').delete().eq('id', id);
  }

  /// `live_stream_status` is a true singleton — there is always exactly
  /// one row, seeded once and only ever updated, never inserted or
  /// deleted again. supabase-dart's `.update()` throws a client-side
  /// "missing WHERE clause" error if no filter is chained at all
  /// (confirmed live — an admin saving the live stream URL got exactly
  /// this error), regardless of RLS already scoping which row is
  /// visible, so `.not('id', 'is', null)` is required here purely to
  /// satisfy that client-side check — every row (i.e. the one row) has
  /// a non-null `id`, so this changes nothing about which row is
  /// updated versus the unconditional call it replaces.
  Future<void> updateLiveStreamStatusRow(Map<String, dynamic> data) {
    return _client.from('live_stream_status').update(data).not('id', 'is', null);
  }
}
