import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import 'group_call_detail_provider.dart';
import 'group_calls_provider.dart';

part 'group_call_cancel_view_model.g.dart';

/// An admin cancelling a not-yet-started session. Family-keyed by
/// `groupCallId` — a list must let one card's cancel action show a
/// loading state without freezing every other card's.
@riverpod
class GroupCallCancelViewModel extends _$GroupCallCancelViewModel {
  @override
  AsyncValue<void> build(String groupCallId) => const AsyncData(null);

  Future<void> cancel() async {
    state = const AsyncLoading();
    final repository = ref.read(liveCallsRepositoryProvider);
    final result = await repository.cancelGroupCall(groupCallId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) {
      ref
        ..invalidate(groupCallsProvider)
        ..invalidate(groupCallDetailProvider(groupCallId));
    }
  }
}
