import 'package:supabase_flutter/supabase_flutter.dart';

// `testimonies` has only one FK to `profiles` (`user_id`) — no
// disambiguation needed for the author-name join, unlike Phase
// 6/7/10's tables with a second FK for a reply/decision actor.
const String _communitySelectWithAuthor = '*, profiles(display_name)';

/// Thin wrapper over the `testimonies` table. Throws raw exceptions —
/// never catches; the repository is responsible for converting them
/// to a `Failure`. `is_approved` is never accepted as a caller-
/// supplied value on insert/update — it is always sent as `false`, so
/// a determined raw-API caller could not smuggle an approval through
/// even if this datasource had a bug, on top of the RLS `with check`
/// enforcing the same thing server-side.
class TestimonyTrackerRemoteDataSource {
  TestimonyTrackerRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getMyTestimonyRows(String userId) async {
    final rows = await _client
        .from('testimonies')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  // The public feed and the admin review queue run the identical
  // query — RLS alone determines the result set each caller actually
  // gets back (public+approved only, vs. every public row regardless
  // of approval for an admin). Two names, one query, matching the
  // repository's two semantically distinct methods.
  Future<List<Map<String, dynamic>>> getPublicTestimonyRows() =>
      _getVisibleCommunityTestimonyRows();

  Future<List<Map<String, dynamic>>> getReviewTestimonyRows() =>
      _getVisibleCommunityTestimonyRows();

  Future<List<Map<String, dynamic>>> _getVisibleCommunityTestimonyRows() async {
    final rows = await _client
        .from('testimonies')
        .select(_communitySelectWithAuthor)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertTestimony({
    required String userId,
    required String description,
    required bool isPublic,
    String? title,
  }) {
    return _client.from('testimonies').insert({
      'user_id': userId,
      'title': title,
      'description': description,
      'is_public': isPublic,
      'is_approved': false,
    });
  }

  Future<void> updateTestimonyRow({
    required String id,
    required String description,
    required bool isPublic,
    String? title,
  }) {
    return _client
        .from('testimonies')
        .update({
          'title': title,
          'description': description,
          'is_public': isPublic,
          'is_approved': false,
        })
        .eq('id', id);
  }

  Future<void> deleteTestimonyRow(String id) {
    return _client.from('testimonies').delete().eq('id', id);
  }

  Future<void> approveTestimonyRow(String id) {
    return _client.from('testimonies').update({'is_approved': true}).eq(
      'id',
      id,
    );
  }
}
