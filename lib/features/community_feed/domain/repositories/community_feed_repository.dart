import '../../../../core/error/result.dart';
import '../entities/community_comment.dart';
import '../entities/community_post.dart';

abstract class CommunityFeedRepository {
  Future<Result<List<CommunityPost>>> getFeedPosts();

  Future<Result<void>> createPost({
    required String authorId,
    String? body,
    String? imageUrl,
  });

  /// Self-initiated or admin-moderated — RLS is the only enforcement,
  /// no client-side "am I the author or an admin" check here.
  Future<Result<void>> deletePost(String postId);

  /// True if the signed-in user has already liked this post — a true
  /// toggle, unlike prayer_wall's one-directional reaction.
  Future<Result<bool>> getMyLike({
    required String postId,
    required String userId,
  });

  Future<Result<void>> likePost({required String postId, required String userId});

  Future<Result<void>> unlikePost({required String postId, required String userId});

  Future<Result<List<CommunityComment>>> getComments(String postId);

  Future<Result<void>> addComment({
    required String postId,
    required String authorId,
    required String body,
  });

  Future<Result<void>> deleteComment(String commentId);
}
