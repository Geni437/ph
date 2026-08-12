import '../../../../core/error/result.dart';
import '../entities/recurring_gift.dart';

/// Deliberately separate from `GivingRepository` — this drives Stripe's
/// `PaymentSheet`/`SetupIntent` SDK and calls the Supabase Edge Functions
/// in `supabase/functions/`, rather than reading/writing one Supabase
/// table. Same "the odd one out" reasoning `DownloadRepository` used in
/// Phase 3 for local-file management.
abstract class GivingPaymentService {
  /// Creates a Stripe PaymentIntent for a one-time gift and presents
  /// Stripe's `PaymentSheet` for the member to complete it. A successful
  /// return here means the sheet reported success — not proof the gift is
  /// confirmed; only `stripe-webhook` updating the matching `gifts` row is.
  Future<Result<void>> giveOnce({
    required String fundId,
    required int amountCents,
    required String currency,
  });

  /// Confirms a payment method via a `SetupIntent` + `PaymentSheet`, then
  /// creates the Stripe Subscription backing a recurring gift.
  Future<Result<void>> giveRecurring({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  });

  Future<Result<void>> cancelRecurringGift(String recurringGiftId);
}
