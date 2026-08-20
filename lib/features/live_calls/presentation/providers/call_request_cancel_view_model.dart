import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'my_call_requests_provider.dart';

part 'call_request_cancel_view_model.g.dart';

/// A requester cancelling their own not-yet-started request. Family-keyed
/// by `requestId` — a My Calls list must let one row's cancel action show
/// a loading state without freezing every other row's, same reasoning
/// `MembershipDecisionViewModel` used.
@riverpod
class CallRequestCancelViewModel extends _$CallRequestCancelViewModel {
  @override
  AsyncValue<void> build(String requestId) => const AsyncData(null);

  Future<void> cancel() async {
    state = const AsyncLoading();
    final requesterId = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.cancelCallRequest(
      requestId: requestId,
      requesterId: requesterId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myCallRequestsProvider(requesterId));
  }
}
