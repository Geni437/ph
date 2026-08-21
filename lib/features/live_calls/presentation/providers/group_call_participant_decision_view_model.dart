import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'group_call_participants_provider.dart';
import 'pending_group_call_participant_count_provider.dart';

part 'group_call_participant_decision_view_model.g.dart';

/// An admin's approve/decline action on one pending participant.
/// Family-keyed by `(groupCallId, userId)`, same reasoning as
/// `MembershipDecisionViewModel`.
@riverpod
class GroupCallParticipantDecisionViewModel
    extends _$GroupCallParticipantDecisionViewModel {
  @override
  AsyncValue<void> build(String groupCallId, String userId) => const AsyncData(null);

  Future<void> approve() => _decide(approve: true);

  Future<void> decline() => _decide(approve: false);

  Future<void> _decide({required bool approve}) async {
    state = const AsyncLoading();
    final decidedBy = ref.read(currentUserIdProvider);
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.decideGroupCallParticipant(
      groupCallId: groupCallId,
      userId: userId,
      decidedBy: decidedBy,
      approve: approve,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(groupCallParticipantsProvider(groupCallId))
        ..invalidate(pendingGroupCallParticipantCountProvider);
    }
  }
}
