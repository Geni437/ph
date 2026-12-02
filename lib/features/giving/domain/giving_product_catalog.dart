import 'entities/giving_frequency.dart';

/// The fixed catalog of Google Play (and, later, Apple) products behind
/// Giving. Unlike the old Stripe/PayPal flow, an in-app purchase has a
/// fixed price set in the store console — a member picks one of these
/// preset amounts, not an arbitrary typed one. Every id here must exist,
/// with this exact id and price, as a product (one-time) or subscription
/// (weekly/monthly) in Google Play Console — see
/// `supabase/functions/README.md` for the full setup spec.
abstract final class GivingProductCatalog {
  static const List<int> tierAmountsCents = [500, 1000, 2000, 5000, 10000];

  static String productIdFor({
    required GivingFrequency frequency,
    required int amountCents,
  }) {
    final String prefix = switch (frequency) {
      GivingFrequency.oneTime => 'gift_one_time',
      GivingFrequency.weekly => 'gift_weekly',
      GivingFrequency.monthly => 'gift_monthly',
    };
    return '${prefix}_$amountCents';
  }

  /// The frequency a gift product id stands for, or null when [productId]
  /// is not one of ours.
  static GivingFrequency? frequencyOf(String productId) {
    for (final GivingFrequency frequency in GivingFrequency.values) {
      for (final int amountCents in tierAmountsCents) {
        if (productIdFor(frequency: frequency, amountCents: amountCents) ==
            productId) {
          return frequency;
        }
      }
    }
    return null;
  }

  static List<String> get allProductIds => [
    for (final frequency in GivingFrequency.values)
      for (final amountCents in tierAmountsCents)
        productIdFor(frequency: frequency, amountCents: amountCents),
  ];
}
