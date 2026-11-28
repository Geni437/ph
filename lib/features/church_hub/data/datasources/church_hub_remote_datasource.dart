import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the Church Hub tables. Throws raw exceptions — never
/// catches; the repository is responsible for converting them to a
/// `Failure`.
class ChurchHubRemoteDataSource {
  ChurchHubRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getServiceTimeRows() async {
    final rows = await _client
        .from('service_times')
        .select()
        .eq('is_active', true)
        .order('day_of_week')
        .order('sort_order');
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
}
