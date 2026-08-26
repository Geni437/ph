import '../../../../core/error/result.dart';
import '../entities/paypal_checkout.dart';
import '../entities/recurring_gift.dart';

/// Deliberately separate from `GivingRepository` — this drives PayPal's
/// hosted checkout (via the Supabase Edge Functions in
/// `supabase/functions/`) rather than reading/writing one Supabase
/// table. Same "the odd one out" reasoning `DownloadRepository` used in
/// Phase 3 for local-file management.
///
/// PayPal has no equivalent of Stripe's in-app `PaymentSheet` — approval
/// happens on a PayPal-hosted page, opened in-app via
/// `PaypalCheckoutScreen`. Every checkout is therefore a two-step
/// create-then-confirm pair: create returns the URL to show the member,
/// confirm is called once that page reports the member approved it.
abstract class GivingPaymentService {
  /// Creates a PayPal order for a one-time gift and returns the checkout
  /// approval URL to open in `PaypalCheckoutScreen`.
  Future<Result<PaypalCheckout>> createOneTimeCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
  });

  /// Captures a one-time order after the member approved it — the actual
  /// point money moves. A successful return here means PayPal itself
  /// confirmed the capture, not just that the approval page closed.
  Future<Result<void>> captureOneTimeCheckout(String orderId);

  /// Creates a PayPal subscription for a recurring gift and returns the
  /// checkout approval URL.
  Future<Result<PaypalCheckout>> createRecurringCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  });

  /// Confirms a subscription is active after the member approved it, and
  /// records the matching `recurring_gifts` row.
  Future<Result<void>> confirmRecurringCheckout(String subscriptionId);

  Future<Result<void>> cancelRecurringGift(String recurringGiftId);
}
