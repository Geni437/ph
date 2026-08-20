import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'admin_call_requests_provider.dart';

part 'call_request_decision_view_model.g.dart';

/// An admin's approve/decline/reschedule/assign action on one request.
/// Family-keyed by `requestId` — a dashboard list must let one row's
/// action show a loading state without freezing every other row's,
/// same reasoning `MembershipDecisionViewModel` used.
@riverpod
class CallRequestDecisionViewModel extends _$CallRequestDecisionViewModel {
  @override
  AsyncValue<void> build(String requestId) => const AsyncData(null);

  Future<void> approve({String? assignedAdminId, DateTime? scheduledTime}) =>
      _decide(approve: true, assignedAdminId: assignedAdminId, scheduledTime: scheduledTime);

  Future<void> decline() => _decide(approve: false);

  Future<void> reschedule(DateTime newTime) async {
    state = const AsyncLoading();
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.rescheduleCallRequest(
      requestId: requestId,
      newTime: newTime,
    );
    _applyResult(result);
  }

  Future<void> assign(String adminId) async {
    state = const AsyncLoading();
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.assignCallRequest(
      requestId: requestId,
      adminId: adminId,
    );
    _applyResult(result);
  }

  Future<void> _decide({
    required bool approve,
    String? assignedAdminId,
    DateTime? scheduledTime,
  }) async {
    state = const AsyncLoading();
    final decidedBy = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.decideCallRequest(
      requestId: requestId,
      decidedBy: decidedBy,
      approve: approve,
      assignedAdminId: assignedAdminId,
      scheduledTime: scheduledTime,
    );
    _applyResult(result);
  }

  void _applyResult(Result<void> result) {
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(adminCallRequestsProvider);
  }
}
