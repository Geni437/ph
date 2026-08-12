import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/prayer_requests_repository_impl.dart';
import 'my_prayer_requests_provider.dart';

part 'submit_prayer_request_view_model.g.dart';

/// A one-shot submit action — not family-keyed, since only one submit
/// form exists on screen at a time (unlike `MembershipViewModel`, which
/// needs a per-card loading state for a whole list of ministries).
@riverpod
class SubmitPrayerRequestViewModel extends _$SubmitPrayerRequestViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required String message,
    required bool isAnonymous,
    String? ministryId,
  }) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(prayerRequestsRepositoryProvider);
    final result = await repository.submitRequest(
      userId: userId,
      message: message,
      isAnonymous: isAnonymous,
      ministryId: ministryId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myPrayerRequestsProvider);
  }
}
