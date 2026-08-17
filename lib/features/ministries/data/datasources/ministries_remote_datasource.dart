import 'package:supabase_flutter/supabase_flutter.dart';

const String _ministrySelectWithCategory =
    '*, ministry_categories(name), profiles(display_name)';

// `ministry_members` has two FKs to `profiles` (`user_id`, `decided_by`),
// so the embed must be disambiguated with `!user_id` — otherwise
// PostgREST rejects the query as an ambiguous relationship.
const String _memberSelectWithProfile =
    '*, profiles!user_id(display_name, avatar_url)';

/// Thin wrapper over the ministries/ministry_categories/ministry_members
/// tables. Throws raw exceptions — never catches; the repository is
/// responsible for converting them to a `Failure`. Leader-only methods
/// here have no client-side "am I the leader" check — RLS is the only
/// enforcement, by design.
class MinistriesRemoteDataSource {
  MinistriesRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getMinistryRows() async {
    final rows = await _client
        .from('ministries')
        .select(_ministrySelectWithCategory)
        .order('name');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>> getMinistryRow(String ministryId) {
    return _client
        .from('ministries')
        .select(_ministrySelectWithCategory)
        .eq('id', ministryId)
        .single();
  }

  Future<List<Map<String, dynamic>>> getMinistryCategoryRows() async {
    final rows = await _client
        .from('ministry_categories')
        .select()
        .order('sort_order');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> getMyMembershipRow({
    required String userId,
    required String ministryId,
  }) {
    return _client
        .from('ministry_members')
        .select()
        .eq('user_id', userId)
        .eq('ministry_id', ministryId)
        .maybeSingle();
  }

  /// All of the user's `approved` memberships, joined with their
  /// ministry. Not date-filtered (ministries aren't time-bound the way
  /// events are) — the repository just maps every row.
  Future<List<Map<String, dynamic>>> getMyApprovedMinistryRows(
    String userId,
  ) async {
    final rows = await _client
        .from('ministry_members')
        .select('ministries!inner($_ministrySelectWithCategory)')
        .eq('user_id', userId)
        .eq('status', 'approved');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> upsertMembershipRequest({
    required String userId,
    required String ministryId,
  }) {
    return _client.from('ministry_members').upsert({
      'user_id': userId,
      'ministry_id': ministryId,
      'status': 'pending',
    }, onConflict: 'ministry_id,user_id');
  }

  Future<void> deleteMembership({
    required String userId,
    required String ministryId,
  }) {
    return _client
        .from('ministry_members')
        .delete()
        .eq('user_id', userId)
        .eq('ministry_id', ministryId);
  }

  /// Leader-only in practice (enforced by RLS) — every request/member
  /// row for one ministry, joined with the requester's profile.
  Future<List<Map<String, dynamic>>> getMinistryMemberRows(
    String ministryId,
  ) async {
    final rows = await _client
        .from('ministry_members')
        .select(_memberSelectWithProfile)
        .eq('ministry_id', ministryId);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateMembershipStatus({
    required String ministryId,
    required String userId,
    required String status,
    required String decidedBy,
  }) {
    return _client
        .from('ministry_members')
        .update({
          'status': status,
          'decided_at': DateTime.now().toUtc().toIso8601String(),
          'decided_by': decidedBy,
        })
        .eq('ministry_id', ministryId)
        .eq('user_id', userId);
  }

  Future<void> deleteMember({
    required String ministryId,
    required String userId,
  }) {
    return _client
        .from('ministry_members')
        .delete()
        .eq('ministry_id', ministryId)
        .eq('user_id', userId);
  }

  Future<void> insertMinistry(Map<String, dynamic> data) {
    return _client.from('ministries').insert(data);
  }

  Future<void> updateMinistryRow(String ministryId, Map<String, dynamic> data) {
    return _client.from('ministries').update(data).eq('id', ministryId);
  }

  Future<void> deleteMinistryRow(String ministryId) {
    return _client.from('ministries').delete().eq('id', ministryId);
  }

  /// Count only, across every ministry — cheaper than fetching every
  /// ministry's member rows just to count the pending ones, and doesn't
  /// require a `ministryId` the way [getMinistryMemberRows] does.
  Future<int> getPendingMembershipCount() async {
    final response = await _client
        .from('ministry_members')
        .select()
        .eq('status', 'pending')
        .count(CountOption.exact);
    return response.count;
  }
}
