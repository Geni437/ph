import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import 'feed_posts_provider.dart';
import 'post_comments_provider.dart';

part 'comment_delete_view_model.g.dart';

/// Self-initiated or admin-moderated. Family-keyed by `(postId,
/// commentId)` -- `postId` is needed to invalidate the right comment
/// thread, not just the row being deleted.
@riverpod
class CommentDeleteViewModel extends _$CommentDeleteViewModel {
  @override
  AsyncValue<void> build(String postId, String commentId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(communityFeedRepositoryProvider);
    final result = await repository.deleteComment(commentId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(postCommentsProvider(postId))
        ..invalidate(feedPostsProvider);
    }
  }
}
