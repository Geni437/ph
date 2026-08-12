import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import 'ministry_members_provider.dart';

part 'membership_decision_view_model.g.dart';

/// A leader's approve/decline/remove action on one request/member.
/// Family-keyed by `(ministryId, userId)` — a members list must let one
/// row's action show a loading state without freezing every other
/// row's actions too, the same reasoning `RsvpViewModel`/
/// `RecurringGiftCancelViewModel` used.
@riverpod
class MembershipDecisionViewModel extends _$MembershipDecisionViewModel {
  @override
  AsyncValue<void> build(String ministryId, String userId) =>
      const AsyncData(null);

  Future<void> approve() => _decide(approve: true);

  Future<void> decline() => _decide(approve: false);

  Future<void> _decide({required bool approve}) async {
    state = const AsyncLoading();
    final decidedBy = ref.read(currentUserIdProvider);
    final repository = ref.read(ministriesRepositoryProvider);
    final result = await repository.decideMembership(
      ministryId: ministryId,
      userId: userId,
      decidedBy: decidedBy,
      approve: approve,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(ministryMembersProvider(ministryId));
  }

  Future<void> remove() async {
    state = const AsyncLoading();
    final repository = ref.read(ministriesRepositoryProvider);
    final result = await repository.removeMember(
      ministryId: ministryId,
      userId: userId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(ministryMembersProvider(ministryId));
  }
}
