import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import 'feed_posts_provider.dart';
import 'post_comments_provider.dart';

part 'comment_form_view_model.g.dart';

/// Adding a comment to one post — family-keyed by `postId` so composing
/// on one post's thread doesn't disable another's.
@riverpod
class CommentFormViewModel extends _$CommentFormViewModel {
  @override
  AsyncValue<void> build(String postId) => const AsyncData(null);

  Future<void> submit(String body) async {
    state = const AsyncLoading();
    final authorId = ref.read(currentUserIdProvider);
    final repository = ref.read(communityFeedRepositoryProvider);
    final result = await repository.addComment(
      postId: postId,
      authorId: authorId,
      body: body,
    );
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
