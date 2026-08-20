import 'package:supabase_flutter/supabase_flutter.dart';

// `call_requests` has two FKs to `profiles` (`requester_id`,
// `assigned_admin_id`), so both embeds must be disambiguated —
// otherwise PostgREST rejects the query as an ambiguous relationship.
const String _callRequestSelectWithProfiles =
    '*, requester:profiles!requester_id(display_name, avatar_url), '
    'assigned_admin:profiles!assigned_admin_id(display_name, avatar_url)';

/// Thin wrapper over `call_requests` and the `profiles_select_admin_staff`
/// carve-out on `profiles`. Throws raw exceptions — never catches; the
/// repository is responsible for converting them to a `Failure`. No
/// client-side role/ownership checks — RLS is the only enforcement.
class LiveCallsRemoteDataSource {
  LiveCallsRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getAdminStaffRows() async {
    final rows = await _client
        .from('profiles')
        .select('id, display_name, avatar_url')
        .eq('role', 'admin')
        .order('display_name');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getMyCallRequestRows(
    String userId,
  ) async {
    final rows = await _client
        .from('call_requests')
        .select(_callRequestSelectWithProfiles)
        .eq('requester_id', userId)
        .order('preferred_time', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>> getCallRequestRow(String requestId) {
    return _client
        .from('call_requests')
        .select(_callRequestSelectWithProfiles)
        .eq('id', requestId)
        .single();
  }

  Future<void> insertCallRequest(Map<String, dynamic> data) {
    return _client.from('call_requests').insert(data);
  }

  Future<void> cancelCallRequestRow({
    required String requestId,
    required String requesterId,
  }) {
    return _client
        .from('call_requests')
        .update({'status': 'cancelled'})
        .eq('id', requestId)
        .eq('requester_id', requesterId);
  }

  /// Dashboard-wide — every request, every status. Admin-only in
  /// practice, enforced by RLS.
  Future<List<Map<String, dynamic>>> getAdminCallRequestRows() async {
    final rows = await _client
        .from('call_requests')
        .select(_callRequestSelectWithProfiles)
        .order('preferred_time', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateCallRequestRow(
    String requestId,
    Map<String, dynamic> data,
  ) {
    return _client.from('call_requests').update(data).eq('id', requestId);
  }
}
