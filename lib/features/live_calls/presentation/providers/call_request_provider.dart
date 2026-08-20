import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../../domain/entities/call_request.dart';

part 'call_request_provider.g.dart';

/// One request by id, family-keyed — the detail and in-call screens
/// re-fetch this to notice status changes (e.g. the host ending the
/// call), same polling convention `call_session_controller` uses.
@riverpod
Future<CallRequest> callRequest(Ref ref, String requestId) async {
  final repository = ref.watch(liveCallsRepositoryProvider);
  final result = await repository.getCallRequest(requestId);
  return result.fold((failure) => throw failure, (data) => data);
}
