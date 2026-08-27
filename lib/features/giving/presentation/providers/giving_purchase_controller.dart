import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/giving_product_catalog.dart';
import '../state/giving_form_state.dart';
import 'gift_history_provider.dart';
import 'giving_purchase_state.dart';
import 'recurring_gifts_provider.dart';

/// Drives one Google Play (later, also Apple) purchase for a gift.
/// Deliberately **not** a `@riverpod`/`Future`+`Result` provider like the
/// rest of this feature — `InAppPurchase`'s `purchaseStream` is
/// callback/stream-driven, not a single async read/write, the same
/// reasoning `CallSessionController` used for Agora's event-driven SDK.
///
/// A one-time gift is bought as a *consumable* (can be bought again);
/// a recurring gift's product is a subscription, bought as
/// *non-consumable* — that split is what `buyConsumable`/
/// `buyNonConsumable` actually mean in this package, not literally about
/// consuming anything.
class GivingPurchaseController extends Notifier<GivingPurchaseState> {
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  String? _pendingFundId;
  GivingFrequency? _pendingFrequency;

  @override
  GivingPurchaseState build() {
    _subscription = InAppPurchase.instance.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (Object error) {
        state = GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: error.toString(),
        );
      },
    );
    ref.onDispose(() => unawaited(_subscription?.cancel()));
    return const GivingPurchaseState();
  }

  Future<void> buy({
    required String fundId,
    required int amountCents,
    required GivingFrequency frequency,
  }) async {
    state = const GivingPurchaseState(status: GivingPurchaseStatus.purchasing);

    final bool available = await InAppPurchase.instance.isAvailable();
    if (!available) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage: 'In-app purchases are not available on this device.',
      );
      return;
    }

    final String productId = GivingProductCatalog.productIdFor(
      frequency: frequency,
      amountCents: amountCents,
    );
    final ProductDetailsResponse response = await InAppPurchase.instance
        .queryProductDetails({productId});
    if (response.productDetails.isEmpty) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage: 'This gift amount is not available right now.',
      );
      return;
    }

    _pendingFundId = fundId;
    _pendingFrequency = frequency;

    final purchaseParam = PurchaseParam(
      productDetails: response.productDetails.first,
      applicationUserName: fundId,
    );

    final bool started = frequency == GivingFrequency.oneTime
        ? await InAppPurchase.instance.buyConsumable(purchaseParam: purchaseParam)
        : await InAppPurchase.instance.buyNonConsumable(purchaseParam: purchaseParam);

    if (!started) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage: 'Could not start the purchase.',
      );
    }
  }

  void reset() => state = const GivingPurchaseState();

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = const GivingPurchaseState(
            status: GivingPurchaseStatus.purchasing,
          );
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndRecord(purchase);
        case PurchaseStatus.error:
          state = GivingPurchaseState(
            status: GivingPurchaseStatus.error,
            errorMessage: purchase.error?.message ?? 'Purchase failed.',
          );
          if (purchase.pendingCompletePurchase) {
            await InAppPurchase.instance.completePurchase(purchase);
          }
        case PurchaseStatus.canceled:
          state = const GivingPurchaseState(
            status: GivingPurchaseStatus.canceled,
          );
      }
    }
  }

  Future<void> _verifyAndRecord(PurchaseDetails purchase) async {
    final String? fundId = _pendingFundId;
    final GivingFrequency? frequency = _pendingFrequency;
    // A purchase can arrive here with no pending fund tracked -- e.g. the
    // app was killed between the store confirming the purchase and this
    // stream delivering it, and it gets redelivered on next launch.
    // There's no reliable way to recover which fund it was for in that
    // case, so it's deliberately left unverified/uncompleted here; Google
    // Play auto-refunds an unacknowledged purchase after a few days,
    // which is the safe outcome for this rare edge case.
    if (fundId == null || frequency == null) return;

    state = const GivingPurchaseState(status: GivingPurchaseStatus.verifying);

    final client = ref.read(supabaseClientProvider);
    if (client == null) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage: 'Giving is not configured.',
      );
      return;
    }

    try {
      await client.functions.invoke(
        'verify-google-purchase',
        body: {
          'productId': purchase.productID,
          'purchaseToken': purchase.verificationData.serverVerificationData,
          'fundId': fundId,
          'isSubscription': frequency != GivingFrequency.oneTime,
        },
      );
      if (purchase.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchase);
      }
      _pendingFundId = null;
      _pendingFrequency = null;
      state = const GivingPurchaseState(status: GivingPurchaseStatus.success);
      ref
        ..invalidate(giftHistoryProvider)
        ..invalidate(recurringGiftsProvider);
    } on Object catch (_) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage:
            'Could not confirm this gift. Please contact support if you were charged.',
      );
    }
  }
}

final givingPurchaseControllerProvider =
    NotifierProvider<GivingPurchaseController, GivingPurchaseState>(
      GivingPurchaseController.new,
    );
