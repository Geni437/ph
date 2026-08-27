import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_payment_service_impl.dart';
import '../../domain/entities/recurring_gift.dart';
import 'gift_history_provider.dart';
import 'recurring_gifts_provider.dart';

part 'giving_view_model.g.dart';

/// Orchestrates a one-time or recurring gift: calls `GivingPaymentService`
/// (which drives Stripe's `PaymentSheet`), then invalidates whichever
/// history list the gift affects. Same `AsyncValue<void>`-as-in-flight
/// signal shape as `LoginViewModel`.
@riverpod
class GivingViewModel extends _$GivingViewModel {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> giveOnce({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.giveOnce(
      fundId: fundId,
      amountCents: amountCents,
      currency: currency,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(giftHistoryProvider);
  }

  Future<void> giveRecurring({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.giveRecurring(
      fundId: fundId,
      amountCents: amountCents,
      currency: currency,
      interval: interval,
    );
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(recurringGiftsProvider);
  }
}
