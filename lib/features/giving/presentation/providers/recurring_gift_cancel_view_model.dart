import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/result.dart';
import '../../data/repositories/giving_payment_service_impl.dart';
import 'recurring_gifts_provider.dart';

part 'recurring_gift_cancel_view_model.g.dart';

/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's.
@riverpod
class RecurringGiftCancelViewModel extends _$RecurringGiftCancelViewModel {
  @override
  AsyncValue<void> build(String recurringGiftId) => const AsyncData(null);

  Future<void> cancel() async {
    state = const AsyncLoading();
    final service = ref.read(givingPaymentServiceProvider);
    final result = await service.cancelRecurringGift(recurringGiftId);
    state = result.fold(
      (failure) => AsyncError(failure, StackTrace.current),
      (_) => const AsyncData(null),
    );
    if (result.isSuccess) ref.invalidate(recurringGiftsProvider);
  }
}
