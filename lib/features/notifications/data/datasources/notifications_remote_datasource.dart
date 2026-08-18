import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over `notifications`, read-only from the member side —
/// row-level security already scopes the result to what this user is
/// allowed to see. Throws raw exceptions — never catches; the
/// repository is responsible for converting them to a `Failure`.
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
}
