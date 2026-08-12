import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import 'my_testimonies_provider.dart';
import 'public_testimonies_provider.dart';
import 'testimonies_for_review_provider.dart';

part 'delete_testimony_view_model.g.dart';

/// One delete action, two callers: a member deleting their own
/// testimony, or an admin moderating/rejecting a public one — RLS
/// alone decides which succeeds. Family-keyed by `testimonyId`,
/// mirroring `WallPostModerationViewModel`'s shape. Every list this
/// deletion could plausibly affect is invalidated on success, since
/// which one is currently on screen depends on which caller acted.
@riverpod
class DeleteTestimonyViewModel extends _$DeleteTestimonyViewModel {
  @override
  AsyncValue<void> build(String testimonyId) => const AsyncData(null);

  Future<void> delete() async {
    state = const AsyncLoading();
    final repository = ref.read(testimonyTrackerRepositoryProvider);
    final result = await repository.deleteTestimony(testimonyId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(myTestimoniesProvider)
        ..invalidate(publicTestimoniesProvider)
        ..invalidate(testimoniesForReviewProvider);
    }
  }
}
