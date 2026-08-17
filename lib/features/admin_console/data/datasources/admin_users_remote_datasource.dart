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

  Future<List<Map<String, dynamic>>> getUserRows() async {
    final response = await _client.functions.invoke(
      'admin-list-users',
      method: HttpMethod.get,
    );
    final data = response.data as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['users'] as List);
  }

  Future<void> updateUserRole({
    required String userId,
    required String role,
  }) {
    return _client.from('profiles').update({'role': role}).eq('id', userId);
  }
}
