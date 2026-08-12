import '../../../../core/error/result.dart';
import '../entities/fund.dart';
import '../entities/gift.dart';
import '../entities/recurring_gift.dart';

/// Read-only — every write to `gifts`/`recurring_gifts` happens in a
/// Supabase Edge Function via Stripe (see `GivingPaymentService`), never
/// directly from this repository. Takes `userId` explicitly (like
/// `LiveChurchRepository`) rather than reaching into the auth feature.
abstract class GivingRepository {
  Future<Result<List<Fund>>> getFunds();

  /// Newest-first, one row per charge (a recurring gift contributes one
  /// row per successful/failed invoice, not one row overall).
  Future<Result<List<Gift>>> getGiftHistory(String userId);

  Future<Result<List<RecurringGift>>> getRecurringGifts(String userId);
}
