import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../data/repositories/ministries_repository_impl.dart';
import 'my_membership_provider.dart';
import 'my_ministries_provider.dart';

part 'membership_view_model.g.dart';

/// Family-keyed by `ministryId` — a list of ministry cards must let one
/// card's membership button show a loading state without freezing every
/// other card's button too, the same reasoning `RsvpViewModel` used in
/// Phase 5.
@riverpod
class MembershipViewModel extends _$MembershipViewModel {
  @override
  AsyncValue<void> build(String ministryId) => const AsyncData(null);

  Future<void> requestToJoin() async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(ministriesRepositoryProvider);
    final result = await repository.requestToJoin(
      userId: userId,
      ministryId: ministryId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(myMembershipProvider(ministryId));
  }

  Future<void> leave() async {
    state = const AsyncLoading();
    final userId = ref.read(currentUserIdProvider);
    final repository = ref.read(ministriesRepositoryProvider);
    final result = await repository.leaveMinistry(
      userId: userId,
      ministryId: ministryId,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(myMembershipProvider(ministryId))
        ..invalidate(myMinistriesProvider);
    }
  }
}
