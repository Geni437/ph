import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/testimony_tracker_repository_impl.dart';
import 'public_testimonies_provider.dart';
import 'testimonies_for_review_provider.dart';

part 'approve_testimony_view_model.g.dart';

/// An admin's approve action on one pending testimony. Family-keyed
/// by `testimonyId`, mirroring `PrayerRequestDecisionViewModel`'s
/// shape. Admin-only in practice, enforced by RLS.
@riverpod
class ApproveTestimonyViewModel extends _$ApproveTestimonyViewModel {
  @override
  AsyncValue<void> build(String testimonyId) => const AsyncData(null);

  Future<void> approve() async {
    state = const AsyncLoading();
    final repository = ref.read(testimonyTrackerRepositoryProvider);
    final result = await repository.approveTestimony(testimonyId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(testimoniesForReviewProvider)
        ..invalidate(publicTestimoniesProvider);
    }
  }
}
