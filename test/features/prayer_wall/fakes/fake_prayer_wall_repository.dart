import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer_wall/domain/entities/prayer_wall_post.dart';
import 'package:kingdom_platform/features/prayer_wall/domain/repositories/prayer_wall_repository.dart';

final PrayerWallPost testWallPost = PrayerWallPost(
  id: 'w1',
  message: 'Grateful for this community.',
  isAnonymous: false,
  createdAt: DateTime(2026, 8),
  prayingCount: 2,
  posterName: 'Jane Doe',
);

final PrayerWallPost testAnonymousWallPost = PrayerWallPost(
  id: 'w2',
  message: 'Please pray for healing in my family.',
  isAnonymous: true,
  createdAt: DateTime(2026, 8, 2),
  prayingCount: 0,
);

/// Hand-written test double — same pattern as
/// `FakePrayerRequestsRepository`.
class FakePrayerWallRepository implements PrayerWallRepository {
  FakePrayerWallRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<PrayerWallPost> postsToReturn = [testWallPost, testAnonymousWallPost];
  final Set<String> reactedPostIds = {};
  ({String userId, String message, bool isAnonymous})? lastSubmitArgs;
  String? lastDeletedPostId;
  int deletePostCallCount = 0;

  @override
  Future<Result<List<PrayerWallPost>>> getWallPosts() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(postsToReturn);
  }

  @override
  Future<Result<bool>> getMyReaction({
    required String postId,
    required String userId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(reactedPostIds.contains(postId));
  }

  @override
  Future<Result<void>> submitPost({
    required String userId,
    required String message,
    required bool isAnonymous,
  }) async {
    lastSubmitArgs = (
      userId: userId,
      message: message,
      isAnonymous: isAnonymous,
    );
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> addReaction({
    required String postId,
    required String userId,
  }) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    reactedPostIds.add(postId);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deletePost(String postId) async {
    deletePostCallCount++;
    lastDeletedPostId = postId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
