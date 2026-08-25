import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import 'feed_posts_provider.dart';
import 'my_post_like_provider.dart';

part 'post_like_view_model.g.dart';

/// A true like/unlike toggle — family-keyed by `postId` so one post's
/// button doesn't freeze every other post's in the feed list.
@riverpod
class PostLikeViewModel extends _$PostLikeViewModel {
  @override
  AsyncValue<void> build(String postId) => const AsyncData(null);

  Future<void> toggle({required bool currentlyLiked}) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(communityFeedRepositoryProvider);
    final result = currentlyLiked
        ? await repository.unlikePost(postId: postId, userId: userId)
        : await repository.likePost(postId: postId, userId: userId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(myPostLikeProvider(postId, userId))
        ..invalidate(feedPostsProvider);
    }
  }
}
