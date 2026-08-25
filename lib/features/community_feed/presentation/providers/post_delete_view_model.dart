import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/community_feed_repository_impl.dart';
import 'feed_posts_provider.dart';

part 'post_delete_view_model.g.dart';

/// Self-initiated or admin-moderated (RLS is the only enforcement).
/// Family-keyed by `postId`.
@riverpod
class PostDeleteViewModel extends _$PostDeleteViewModel {
  @override
  AsyncValue<void> build(String postId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(communityFeedRepositoryProvider);
    final result = await repository.deletePost(postId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(feedPostsProvider);
  }
}
