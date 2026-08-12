import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_wall_repository_impl.dart';
import 'wall_posts_provider.dart';

part 'submit_wall_post_view_model.g.dart';

/// A one-shot submit action — not family-keyed, since only one compose
/// form exists on screen at a time, the same reasoning
/// `SubmitPrayerRequestViewModel` used in Phase 7.
@riverpod
class SubmitWallPostViewModel extends _$SubmitWallPostViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String message,
    required bool isAnonymous,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(prayerWallRepositoryProvider);
    final result = await repository.submitPost(
      userId: userId,
      message: message,
      isAnonymous: isAnonymous,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(wallPostsProvider);
  }
}
