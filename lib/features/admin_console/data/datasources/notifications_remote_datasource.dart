import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `notifications`. Throws raw exceptions — never
/// catches; the repository is responsible for converting them to a
/// `Failure`.
class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getNotificationRows() async {
    final rows = await _client
        .from('notifications')
        .select()
        .order('scheduled_for', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertNotification(Map<String, dynamic> data) {
    return _client.from('notifications').insert(data);
  }

  Future<void> updateNotificationRow(String id, Map<String, dynamic> data) {
    return _client.from('notifications').update(data).eq('id', id);
  }

  Future<void> deleteNotificationRow(String id) {
    return _client.from('notifications').delete().eq('id', id);
  }
}
