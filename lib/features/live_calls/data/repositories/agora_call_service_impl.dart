import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/agora_join_token.dart';
import '../../domain/repositories/agora_call_service.dart';

part 'agora_call_service_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Live Calls is not configured.',
);

class AgoraCallServiceImpl implements AgoraCallService {
  AgoraCallServiceImpl(this._client);

  final SupabaseClient? _client;

  @override
  Future<Result<AgoraJoinToken>> mintJoinToken({
    required String callType,
    required String callId,
  }) async {
    final client = _client;
    if (client == null) return const Result.failure(_notConfiguredFailure);
    try {
      final response = await client.functions.invoke(
        'mint-agora-token',
        body: {'callType': callType, 'callId': callId},
      );
      final data = response.data as Map<String, dynamic>;
      return Result.success(
        AgoraJoinToken(
          token: data['token'] as String,
          channelName: data['channelName'] as String,
        ),
      );
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }
}

@riverpod
AgoraCallService agoraCallService(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return AgoraCallServiceImpl(client);
}
