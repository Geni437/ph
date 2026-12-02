import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../data/unconfirmed_gift_store.dart';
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
///
/// Money that Google has taken must always end up recorded. A charged gift
/// is written to [UnconfirmedGiftStore] before the server is asked to
/// confirm it, and stays there until the server says yes. Whatever is left
/// (and any subscription Google still reports as unacknowledged) is retried
/// when the app starts and whenever the member signs in. The member shell
/// keeps this controller alive for that reason.
class GivingPurchaseController extends Notifier<GivingPurchaseState> {
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  StreamSubscription<AuthState>? _authSubscription;
  String? _pendingFundId;
  String? _pendingProductId;
  bool _retrying = false;

  static const UnconfirmedGiftStore _store = UnconfirmedGiftStore();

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
    ref.listen<SupabaseClient?>(supabaseClientProvider, (previous, client) {
      unawaited(_authSubscription?.cancel());
      _authSubscription = client?.auth.onAuthStateChange.listen((event) {
        if (event.event == AuthChangeEvent.initialSession ||
            event.event == AuthChangeEvent.signedIn) {
          unawaited(retryUnconfirmedGifts());
        }
      });
    }, fireImmediately: true);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(_authSubscription?.cancel());
    });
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
    _pendingProductId = productId;

    // Google keeps this with the purchase (its obfuscated account id), so
    // the fund can be recovered from the purchase itself if this app is
    // closed before the gift is confirmed.
    final purchaseParam = PurchaseParam(
      productDetails: response.productDetails.first,
      applicationUserName: fundId,
    );

    final bool started = frequency == GivingFrequency.oneTime
        ? await InAppPurchase.instance.buyConsumable(
            purchaseParam: purchaseParam,
          )
        : await InAppPurchase.instance.buyNonConsumable(
            purchaseParam: purchaseParam,
          );

    if (!started) {
      state = const GivingPurchaseState(
        status: GivingPurchaseStatus.error,
        errorMessage: 'Could not start the purchase.',
      );
    }
  }

  void reset() => state = const GivingPurchaseState();

  /// Confirms every gift Google charged that the server hasn't recorded
  /// yet. Safe to call at any time; the server ignores a gift it already
  /// has.
  Future<void> retryUnconfirmedGifts() async {
    if (_retrying) return;
    final SupabaseClient? client = ref.read(supabaseClientProvider);
    if (client == null || client.auth.currentSession == null) return;
    _retrying = true;
    try {
      for (final UnconfirmedGift gift in await _store.all()) {
        await _confirm(gift);
      }
      // A subscription stays with the member's Google account, so Google can
      // hand back one this device never got to confirm (its purchase
      // arrives below as `restored`, unacknowledged).
      if (await InAppPurchase.instance.isAvailable()) {
        await InAppPurchase.instance.restorePurchases();
      }
    } on Object catch (error) {
      AppLogger.warning('Retrying unconfirmed gifts failed: $error');
    } finally {
      _retrying = false;
    }
  }

  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = const GivingPurchaseState(
            status: GivingPurchaseStatus.purchasing,
          );
        case PurchaseStatus.purchased:
          await _recordCharged(purchase, interactive: true);
        case PurchaseStatus.restored:
          // Already-confirmed purchases come back too; only an
          // unacknowledged one still needs the server.
          if (purchase.pendingCompletePurchase) {
            await _recordCharged(purchase, interactive: false);
          }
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

  Future<void> _recordCharged(
    PurchaseDetails purchase, {
    required bool interactive,
  }) async {
    // Everything comes from the purchase itself, except the fund of the
    // purchase this device just started (in case Google didn't keep it). A
    // restored purchase never borrows the fund of one in progress.
    final GivingFrequency? frequency = GivingProductCatalog.frequencyOf(
      purchase.productID,
    );
    final bool isPendingPurchase =
        interactive && purchase.productID == _pendingProductId;
    final String? fundId =
        _fundIdStoredWith(purchase) ??
        (isPendingPurchase ? _pendingFundId : null);
    if (frequency == null || fundId == null) {
      // Not one of our gift products, or a purchase made before the fund
      // was stored with it. Left unacknowledged rather than recorded
      // against a guessed fund.
      AppLogger.warning(
        'Charged purchase ${purchase.productID} has no fund; not recorded.',
      );
      if (interactive) {
        state = const GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: _notRecordedMessage,
        );
      }
      return;
    }
    if (isPendingPurchase) {
      _pendingFundId = null;
      _pendingProductId = null;
    }

    final gift = UnconfirmedGift(
      productId: purchase.productID,
      purchaseToken: purchase.verificationData.serverVerificationData,
      fundId: fundId,
      isSubscription: frequency != GivingFrequency.oneTime,
    );
    await _store.add(gift);
    await _confirm(gift, purchase: purchase, interactive: interactive);
  }

  static String? _fundIdStoredWith(PurchaseDetails purchase) {
    if (purchase is! GooglePlayPurchaseDetails) return null;
    final String? id = purchase.billingClientPurchase.obfuscatedAccountId;
    return (id == null || id.isEmpty) ? null : id;
  }

  /// Asks the server to check [gift] with Google and record it. Returns
  /// whether it was recorded; on failure the gift stays in the store.
  Future<bool> _confirm(
    UnconfirmedGift gift, {
    PurchaseDetails? purchase,
    bool interactive = false,
  }) async {
    if (interactive) {
      state = const GivingPurchaseState(status: GivingPurchaseStatus.verifying);
    }

    final SupabaseClient? client = ref.read(supabaseClientProvider);
    if (client == null) {
      if (interactive) {
        state = const GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: 'Giving is not configured.',
        );
      }
      return false;
    }

    // The Google Play sheet can keep the app in the background long enough
    // for the sign-in to lapse; a stale token is refused by the server.
    if (!await _hasFreshSession(client)) {
      if (interactive) {
        state = const GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: _signInAgainMessage,
        );
      }
      return false;
    }

    try {
      await client.functions.invoke(
        'verify-google-purchase',
        body: {
          'productId': gift.productId,
          'purchaseToken': gift.purchaseToken,
          'fundId': gift.fundId,
          'isSubscription': gift.isSubscription,
        },
      );
    } on FunctionException catch (error) {
      AppLogger.warning(
        'verify-google-purchase ${error.status}: ${error.details}',
      );
      // These answers will never change for this purchase (unknown product
      // or fund, wrong fund, someone else's purchase): stop retrying it.
      final bool permanent = const {400, 403, 404, 409}.contains(error.status);
      if (permanent) await _store.remove(gift.purchaseToken);
      if (interactive) {
        state = GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: switch (error.status) {
            _ when permanent =>
              'We could not record this gift. Please contact the church '
                  'office so it can be added to your giving history.',
            401 => _signInAgainMessage,
            402 =>
              'Google has not confirmed this payment yet. If you were '
                  'charged, it will be added to your giving history once it clears.',
            _ => _notRecordedMessage,
          },
        );
      }
      return false;
    } on Object catch (error) {
      AppLogger.warning('verify-google-purchase failed: $error');
      if (interactive) {
        state = const GivingPurchaseState(
          status: GivingPurchaseStatus.error,
          errorMessage: _notRecordedMessage,
        );
      }
      return false;
    }

    await _store.remove(gift.purchaseToken);
    if (purchase != null && purchase.pendingCompletePurchase) {
      try {
        await InAppPurchase.instance.completePurchase(purchase);
      } on Object catch (error) {
        // The server has already acknowledged it with Google.
        AppLogger.warning('completePurchase after confirmation: $error');
      }
    }
    if (interactive) {
      state = const GivingPurchaseState(status: GivingPurchaseStatus.success);
    }
    ref
      ..invalidate(giftHistoryProvider)
      ..invalidate(recurringGiftsProvider);
    return true;
  }

  static Future<bool> _hasFreshSession(SupabaseClient client) async {
    final Session? session = client.auth.currentSession;
    if (session == null) return false;
    if (!session.isExpired) return true;
    try {
      await client.auth.refreshSession();
      return client.auth.currentSession != null;
    } on Object {
      return false;
    }
  }

  static const String _signInAgainMessage =
      'Your gift went through. Please sign in again so we can record it. '
      'It will be added to your giving history automatically.';

  static const String _notRecordedMessage =
      'Your gift went through, but we could not record it yet. We will keep '
      'trying automatically; contact the church office if it does not appear '
      'in your giving history.';
}

final givingPurchaseControllerProvider =
    NotifierProvider<GivingPurchaseController, GivingPurchaseState>(
      GivingPurchaseController.new,
    );
