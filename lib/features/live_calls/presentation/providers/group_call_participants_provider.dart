import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/group_call_participant.dart';

part 'group_call_participants_provider.g.dart';

/// Host/admin-only in practice, enforced by RLS. Family-keyed by
/// `groupCallId`. The admin participant-management screen filters
/// pending/approved into two sections client-side, same convention as
/// `ministryMembersProvider`.
@riverpod
Future<List<GroupCallParticipant>> groupCallParticipants(
  Ref ref,
  String groupCallId,
) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getGroupCallParticipants(groupCallId);
  return result.fold((failure) => throw failure, (data) => data);
}
