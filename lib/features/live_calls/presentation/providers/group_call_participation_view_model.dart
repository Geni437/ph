import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/group_call.dart';
import 'my_group_participation_provider.dart';

part 'group_call_participation_view_model.g.dart';

/// The signed-in member's own join/leave action for one session.
/// Family-keyed by `groupCallId` — a browse list must let one card's
/// action show a loading state without freezing every other card's.
@riverpod
class GroupCallParticipationViewModel extends _$GroupCallParticipationViewModel {
  @override
  AsyncValue<void> build(String groupCallId) => const AsyncData(null);

  Future<void> joinOrRequest(GroupCall groupCall) async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.joinOrRequestGroupCall(
      groupCallId: groupCallId,
      userId: userId,
      isOpenSession: groupCall.isOpen,
    );
    _applyResult(result, userId);
  }

  Future<void> leave() async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.leaveGroupCall(
      groupCallId: groupCallId,
      userId: userId,
    );
    _applyResult(result, userId);
  }

  void _applyResult(Result<void> result, String userId) {
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref.invalidate(myGroupParticipationProvider(groupCallId, userId));
    }
  }
}
