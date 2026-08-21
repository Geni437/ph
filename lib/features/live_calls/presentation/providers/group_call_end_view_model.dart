import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'group_call_detail_provider.dart';
import 'group_calls_provider.dart';

part 'group_call_end_view_model.g.dart';

/// Host-only in intent (enforced by RLS, not a client-side check) — ends
/// a session for every participant. Reachable from both the in-call
/// screen's host controls and the admin session-management screen.
/// Family-keyed by `groupCallId`.
@riverpod
class GroupCallEndViewModel extends _$GroupCallEndViewModel {
  @override
  AsyncValue<void> build(String groupCallId) => const AsyncData(null);

  Future<void> end() async {
    state = const AsyncLoading();
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.endGroupCall(groupCallId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(groupCallDetailProvider(groupCallId))
        ..invalidate(groupCallsProvider);
    }
  }
}
