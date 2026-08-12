import 'package:supabase_flutter/supabase_flutter.dart';

const String _mySelectWithMinistry = '*, ministries(name)';

// `prayer_requests` has two FKs to `profiles` (`user_id`, `replied_by`),
// so the requester-profile embed must be disambiguated with `!user_id`
// — otherwise PostgREST rejects the query as an ambiguous relationship.
const String _reviewSelectWithJoins =
    '*, profiles!user_id(display_name), ministries(name)';

/// Thin wrapper over the `prayer_requests` table. Throws raw exceptions
/// — never catches; the repository is responsible for converting them
/// to a `Failure`. The review-side method has no client-side "am I
/// allowed to see this" check — RLS is the only enforcement, by design.
class PrayerRequestsRemoteDataSource {
  PrayerRequestsRemoteDataSource(this._client);

  final SupabaseClient _client;

  // Deliberately no `.select()` chained here: PostgREST's `return=
  // representation` (what `.select()` requests) makes it try to read the
  // just-inserted row back under RLS, and `prayer_requests_self_select`
  // (`auth.uid() = user_id`) can never match a null `user_id` — chaining
  // `.select()` here would make every anonymous submission fail with an
  // RLS error, even though the insert itself succeeded. Confirmed live
  // against the real project during Phase 7 verification.
  Future<void> insertPrayerRequest({
    required String? userId,
    required String? ministryId,
    required bool isAnonymous,
    required String message,
  }) {
    return _client.from('prayer_requests').insert({
      'user_id': isAnonymous ? null : userId,
      'ministry_id': ministryId,
      'is_anonymous': isAnonymous,
      'message': message,
    });
  }

  Future<List<Map<String, dynamic>>> getMyPrayerRequestRows(
    String userId,
  ) async {
    final rows = await _client
        .from('prayer_requests')
        .select(_mySelectWithMinistry)
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getPrayerRequestRowsForReview() async {
    final rows = await _client
        .from('prayer_requests')
        .select(_reviewSelectWithJoins)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateStatus({required String id, required String status}) {
    return _client
        .from('prayer_requests')
        .update({'status': status})
        .eq('id', id);
  }

  Future<void> submitReply({
    required String id,
    required String reply,
    required String repliedBy,
  }) {
    return _client
        .from('prayer_requests')
        .update({
          'admin_reply': reply,
          'replied_at': DateTime.now().toUtc().toIso8601String(),
          'replied_by': repliedBy,
        })
        .eq('id', id);
  }
}
