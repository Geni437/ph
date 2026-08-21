import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';

part 'pending_group_call_participant_count_provider.g.dart';

/// Count of pending join requests across every group session — used by
/// `VideoCallsQueueRow`'s combined badge, same reasoning
/// `getPendingMembershipCount` uses for ministries.
@riverpod
Future<int> pendingGroupCallParticipantCount(Ref ref) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getPendingGroupCallParticipantCount();
  return result.fold((failure) => throw failure, (data) => data);
}
