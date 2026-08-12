import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/prayer_wall_repository_impl.dart';
import 'wall_posts_provider.dart';

part 'wall_post_moderation_view_model.g.dart';

/// An admin's delete action on one post. Family-keyed by `postId`,
/// mirroring `MembershipDecisionViewModel.remove()`'s shape.
@riverpod
class WallPostModerationViewModel extends _$WallPostModerationViewModel {
  @override
  AsyncValue<void> build(String postId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(prayerWallRepositoryProvider);
    final result = await repository.deletePost(postId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(wallPostsProvider);
  }
}
