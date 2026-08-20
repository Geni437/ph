import '../../../../core/error/result.dart';
import '../entities/agora_join_token.dart';

/// Deliberately separate from `LiveCallsRepository` — this calls the
/// `mint-agora-token` Edge Function rather than reading/writing a
/// Supabase table directly, same "the odd one out" reasoning
/// `GivingPaymentService` uses for Stripe.
abstract class AgoraCallService {
  Future<Result<AgoraJoinToken>> mintJoinToken({
    required String callType,
    required String callId,
  });
}
