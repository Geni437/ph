import 'package:supabase_flutter/supabase_flutter.dart';

// `prayer_wall_posts` has exactly one FK to `profiles` (`user_id`), so
// this embed needs no `!user_id` disambiguation — unlike Phase 7's
// `prayer_requests`, which has two. `prayer_wall_reactions(count)` is
// PostgREST's embedded-count aggregate; it comes back as a one-element
// array, e.g. `[{"count": 3}]`, confirmed against the live project.
const String _postSelectWithJoins =
    '*, profiles(display_name), prayer_wall_reactions(count)';

/// Thin wrapper over the `prayer_wall_posts`/`prayer_wall_reactions`
/// tables. Throws raw exceptions — never catches; the repository is
/// responsible for converting them to a `Failure`.
class PrayerWallRemoteDataSource {
  PrayerWallRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getWallPostRows() async {
    final rows = await _client
        .from('prayer_wall_posts')
        .select(_postSelectWithJoins)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<Map<String, dynamic>?> getMyReactionRow({
    required String postId,
    required String userId,
  }) {
    return _client
        .from('prayer_wall_reactions')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();
  }

  // Deliberately no `.select()` chained — same reasoning as Phase 7's
  // `PrayerRequestsRemoteDataSource.insertPrayerRequest`: requesting a
  // return representation on an anonymous insert would make Postgres
  // try to read the row back under `prayer_wall_posts_select_
  // authenticated`, which is actually fine here (that policy is a
  // public `using (true)`, unlike `prayer_requests_self_select`) — but
  // omitting `.select()` is kept anyway for consistency and because
  // this insert doesn't need the row back.
  Future<void> insertWallPost({
    required String? userId,
    required bool isAnonymous,
    required String message,
  }) {
    return _client.from('prayer_wall_posts').insert({
      'user_id': isAnonymous ? null : userId,
      'is_anonymous': isAnonymous,
      'message': message,
    });
  }

  Future<void> insertReaction({
    required String postId,
    required String userId,
  }) {
    return _client.from('prayer_wall_reactions').insert({
      'post_id': postId,
      'user_id': userId,
    });
  }

  Future<void> deleteWallPost(String postId) {
    return _client.from('prayer_wall_posts').delete().eq('id', postId);
  }
}
