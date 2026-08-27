import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/env.dart';
import '../logging/app_logger.dart';

part 'stripe_initializer_provider.g.dart';

/// Configures the Stripe SDK exactly once. Same no-op-when-unconfigured
/// shape as `SupabaseInitializer` — Giving isn't usable without a
/// publishable key, but the app must still boot cleanly without one.
@Riverpod(keepAlive: true)
class StripeInitializer extends _$StripeInitializer {
  @override
  Future<bool> build() async {
    if (!Env.isStripeConfigured) {
      AppLogger.warning(
        'Stripe is not configured (no --dart-define-from-file supplied); '
        'Giving will be unavailable.',
      );
      return false;
    }
    Stripe.publishableKey = Env.stripePublishableKey;
    await Stripe.instance.applySettings();
    return true;
  }
}
