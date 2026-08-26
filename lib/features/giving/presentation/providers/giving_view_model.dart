import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_payment_service_impl.dart';
import '../../domain/entities/paypal_checkout.dart';
import '../../domain/entities/recurring_gift.dart';
import 'gift_history_provider.dart';
import 'recurring_gifts_provider.dart';

part 'giving_view_model.g.dart';

/// Orchestrates a one-time or recurring gift through PayPal's two-step
/// checkout: `startOneTime`/`startRecurring` create the order/subscription
/// and return where to send the member for approval; `completeOneTime`/
/// `completeRecurring` finalize it once `PaypalCheckoutScreen` reports
/// approval. Same `AsyncValue<void>`-as-in-flight signal shape as
/// `LoginViewModel`.
@riverpod
class GivingViewModel extends _$GivingViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<PaypalCheckout?> startOneTime({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.createOneTimeCheckout(
      fundId: fundId,
      amountCents: amountCents,
      currency: currency,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result.dataOrNull;
  }

  Future<void> completeOneTime(String orderId) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.captureOneTimeCheckout(orderId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(giftHistoryProvider);
  }

  Future<PaypalCheckout?> startRecurring({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.createRecurringCheckout(
      fundId: fundId,
      amountCents: amountCents,
      currency: currency,
      interval: interval,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    return result.dataOrNull;
  }

  Future<void> completeRecurring(String subscriptionId) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.confirmRecurringCheckout(subscriptionId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(recurringGiftsProvider);
  }
}
