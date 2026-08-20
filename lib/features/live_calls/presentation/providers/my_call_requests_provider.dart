import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/call_request.dart';

part 'my_call_requests_provider.g.dart';

/// The signed-in member's own requests, every status — the My Calls
/// screen partitions by [CallRequestX.stage] client-side.
@riverpod
Future<List<CallRequest>> myCallRequests(Ref ref, String userId) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getMyCallRequests(userId);
  return result.fold((failure) => throw failure, (data) => data);
}
