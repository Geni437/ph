import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/group_call_participant.dart';

part 'my_group_participation_provider.g.dart';

/// Null if the signed-in user has never requested/joined this session (or
/// has since left) — same "null means no row" shape as
/// `getMyMembership`/`MinistryMembership?`. Family-keyed by `(groupCallId,
/// userId)`.
@riverpod
Future<GroupCallParticipant?> myGroupParticipation(
  Ref ref,
  String groupCallId,
  String userId,
) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getMyParticipation(
    groupCallId: groupCallId,
    userId: userId,
  );
  return result.fold((failure) => throw failure, (data) => data);
}
