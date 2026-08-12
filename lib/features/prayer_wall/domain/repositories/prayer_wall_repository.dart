import '../../../../core/error/result.dart';
import '../entities/prayer_wall_post.dart';

/// One repository — reacting/moderating is still just reads/writes on
/// two small tables, no external service involved, the same shape
/// `PrayerRequestsRepository`/`MinistriesRepository` used.
abstract class PrayerWallRepository {
  /// All posts, newest first, with each post's praying count.
  Future<Result<List<PrayerWallPost>>> getWallPosts();

  /// Whether the signed-in user has already reacted to this post.
  Future<Result<bool>> getMyReaction({
    required String postId,
    required String userId,
  });

  /// `userId` is ignored by the datasource when [isAnonymous] is true —
  /// the insert always sends a null `user_id` in that case, the same
  /// safety net `PrayerRequestsRepository.submitRequest` uses.
  Future<Result<void>> submitPost({
    required String userId,
    required String message,
    required bool isAnonymous,
  });

  Future<Result<void>> addReaction({
    required String postId,
    required String userId,
  });

  /// Admin-only in practice, enforced by RLS.
  Future<Result<void>> deletePost(String postId);
}
