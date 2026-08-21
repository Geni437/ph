import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/group_call.dart';

part 'group_call_detail_provider.g.dart';

/// One session by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending it).
@riverpod
Future<GroupCall> groupCallDetail(Ref ref, String groupCallId) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getGroupCall(groupCallId);
  return result.fold((failure) => throw failure, (data) => data);
}
