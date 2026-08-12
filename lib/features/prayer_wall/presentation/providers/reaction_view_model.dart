import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_wall_repository_impl.dart';
import 'my_reaction_provider.dart';
import 'wall_posts_provider.dart';

part 'reaction_view_model.g.dart';

/// A member's one-directional "praying" tap on one post. Family-keyed
/// by `postId` — a feed of posts must let one post's reaction button
/// show a loading state without freezing every other post's button
/// too, the same reasoning `RsvpViewModel`/`MembershipViewModel` used.
@riverpod
class ReactionViewModel extends _$ReactionViewModel {
  @override
  AsyncValue<void> build(String postId) => const AsyncData(null);

  Future<void> react() async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(prayerWallRepositoryProvider);
    final result = await repository.addReaction(postId: postId, userId: userId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(wallPostsProvider)
        ..invalidate(myReactionProvider(postId));
    }
  }
}
