import 'package:supabase_flutter/supabase_flutter.dart';

const String _postSelectWithCounts =
    '*, profiles(display_name, avatar_url), '
    'community_post_likes(count), community_post_comments(count)';

const String _commentSelectWithProfile = '*, profiles(display_name, avatar_url)';

/// Thin wrapper over `community_posts`/`community_post_likes`/
/// `community_post_comments`. Throws raw exceptions — never catches; the
/// repository is responsible for converting them to a `Failure`. No
/// client-side role/ownership checks — RLS is the only enforcement.
class CommunityFeedRemoteDataSource {
  CommunityFeedRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getFeedPostRows() async {
    final rows = await _client
        .from('community_posts')
        .select(_postSelectWithCounts)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertPost(Map<String, dynamic> data) {
    return _client.from('community_posts').insert(data);
  }

  Future<void> deletePostRow(String postId) {
    return _client.from('community_posts').delete().eq('id', postId);
  }

  Future<Map<String, dynamic>?> getMyLikeRow({
    required String postId,
    required String userId,
  }) {
    return _client
        .from('community_post_likes')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();
  }

  Future<void> insertLike({required String postId, required String userId}) {
    return _client.from('community_post_likes').insert({
      'post_id': postId,
      'user_id': userId,
    });
  }

  Future<void> deleteLike({required String postId, required String userId}) {
    return _client
        .from('community_post_likes')
        .delete()
        .eq('post_id', postId)
        .eq('user_id', userId);
  }

  Future<List<Map<String, dynamic>>> getCommentRows(String postId) async {
    final rows = await _client
        .from('community_post_comments')
        .select(_commentSelectWithProfile)
        .eq('post_id', postId)
        .order('created_at');
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> insertComment(Map<String, dynamic> data) {
    return _client.from('community_post_comments').insert(data);
  }

  Future<void> deleteCommentRow(String commentId) {
    return _client.from('community_post_comments').delete().eq('id', commentId);
  }
}
