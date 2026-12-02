import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper — the read goes through the `admin-list-users` Edge
/// Function (the only way to see `auth.users` fields at all), while the
/// write is a plain RLS-scoped `profiles` update, the same shape every
/// other admin datasource in this app uses. Throws raw exceptions —
/// never catches; the repository is responsible for converting them to
/// a `Failure`.
class AdminUsersRemoteDataSource {
  AdminUsersRemoteDataSource(this._client);

  final SupabaseClient _client;

  /// Reads through the `admin_list_users()` database function (migration
  /// 00073), which returns the same rows the `admin-list-users` Edge Function
  /// did, admin-only. The Edge Function was never deployed, so the Users page
  /// waited forever.
  Future<List<Map<String, dynamic>>> getUserRows() async {
    final Object? data = await _client.rpc<Object?>('admin_list_users').timeout(const Duration(seconds: 20));
    return List<Map<String, dynamic>>.from((data as List?) ?? const []);
  }

  Future<void> updateUserRole({
    required String userId,
    required String role,
  }) {
    return _client.from('profiles').update({'role': role}).eq('id', userId);
  }

  /// Calls the admin-only `admin-manage-user` Edge Function.
  Future<void> manageUser(Map<String, dynamic> body) async {
    await _client.functions.invoke('admin-manage-user', body: body).timeout(const Duration(seconds: 30));
  }
}
