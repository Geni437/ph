import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/group_call.dart';

part 'group_calls_provider.g.dart';

/// Every session, every status — browsable by any member (RLS grants
/// open select). Both the member browse screen and the admin dashboard's
/// Group tab partition by [GroupCallX.stage] client-side.
@riverpod
Future<List<GroupCall>> groupCalls(Ref ref) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getGroupCalls();
  return result.fold((failure) => throw failure, (data) => data);
}
