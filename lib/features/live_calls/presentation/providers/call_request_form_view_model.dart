import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'my_call_requests_provider.dart';

part 'call_request_form_view_model.g.dart';

/// Submits a new 1-on-1 call request. A one-shot, non-family provider —
/// only one request form is on screen at a time.
@riverpod
class CallRequestFormViewModel extends _$CallRequestFormViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit({
    required DateTime preferredTime,
    required String reason,
    String? assignedAdminId,
  }) async {
    state = const AsyncLoading();
    final requesterId = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.requestCall(
      requesterId: requesterId,
      preferredTime: preferredTime,
      reason: reason,
      assignedAdminId: assignedAdminId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myCallRequestsProvider(requesterId));
  }
}
