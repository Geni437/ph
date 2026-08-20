import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/call_request.dart';

part 'admin_call_requests_provider.g.dart';

/// Every 1-on-1 request, every status — admin-only in practice (enforced
/// by RLS, not a client-side check). The admin dashboard partitions by
/// [CallRequestX.stage] client-side, same fetch-all convention
/// `ministryMembers`/`PrayerRequestsQueueRow` use.
@riverpod
Future<List<CallRequest>> adminCallRequests(Ref ref) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getAdminCallRequests();
  return result.fold((failure) => throw failure, (data) => data);
}
