import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper over the `profiles` table. Throws raw exceptions — never
/// catches; the repository is responsible for converting them to a
/// `Failure`.
class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> getProfileRow(String userId) => _client
      .from('profiles')
      .select()
      .eq('id', userId)
      .single();

  Future<void> updateAvatarUrl(String userId, String? avatarUrl) => _client
      .from('profiles')
      .update({'avatar_url': avatarUrl})
      .eq('id', userId);
}
