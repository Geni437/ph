import '../../../../core/error/result.dart';
import '../entities/admin_gift.dart';
import '../entities/admin_recurring_gift.dart';
import '../entities/fund.dart';
import '../entities/gift.dart';
import '../entities/recurring_gift.dart';

/// `gifts`/`recurring_gifts` stay read-only here — every write to either
/// happens in a Supabase Edge Function via Stripe (see
/// `GivingPaymentService`), never directly from this repository. `funds`
/// is different: it's a plain admin-managed catalog table, same as
/// `sermons`/`events`/etc, so this repository owns its full CRUD. Takes
/// `userId` explicitly (like `LiveChurchRepository`) rather than reaching
/// into the auth feature.
abstract class GivingRepository {
  Future<Result<List<Fund>>> getFunds();

  /// Newest-first, one row per charge (a recurring gift contributes one
  /// row per successful/failed invoice, not one row overall).
  Future<Result<List<Gift>>> getGiftHistory(String userId);

  Future<Result<List<RecurringGift>>> getRecurringGifts(String userId);

  /// Every member's gifts, newest first — admin-only in practice, backed
  /// by the `gifts_admin_select` RLS policy. A non-admin gets an empty
  /// list back, not an error.
  Future<Result<List<AdminGift>>> getAllGifts();

  /// Admin-only in practice, backed by `recurring_gifts_admin_select`.
  Future<Result<List<AdminRecurringGift>>> getAllRecurringGifts();

  /// Admin authoring — every fund regardless of active state, unlike
  /// [getFunds].
  Future<Result<List<Fund>>> getAllFunds();

  Future<Result<void>> createFund(Map<String, dynamic> data);

  Future<Result<void>> updateFund(String fundId, Map<String, dynamic> data);

  Future<Result<void>> deleteFund(String fundId);

  /// Fund id -> total succeeded-gift cents, for campaign progress bars
  /// on the member Giving screen. A privacy-safe aggregate (see
  /// `get_fund_raised_totals` in migration `00036`) — individual gift
  /// rows stay admin-only.
  Future<Result<Map<String, int>>> getFundRaisedTotals();
}
