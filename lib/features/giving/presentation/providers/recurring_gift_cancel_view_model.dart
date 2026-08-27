import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/supabase_client_provider.dart';
import 'recurring_gifts_provider.dart';

part 'recurring_gift_cancel_view_model.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Giving is not configured.',
);

/// Family-keyed by `recurringGiftId` — a list can show several recurring
/// gifts at once, and canceling one shouldn't put every tile's cancel
/// button into a loading state, only that one's. Calls the Edge Function
/// directly rather than through a repository — this is the only write
/// Giving has left outside its own Supabase tables now that Google Play
/// Billing handles the purchase itself, so a whole separate service
/// abstraction (what `GivingPaymentService` was, for Stripe/PayPal)
/// isn't worth keeping for one RPC call.
@riverpod
class RecurringGiftCancelViewModel extends _$RecurringGiftCancelViewModel {
  @override
  AsyncValue<void> build(String recurringGiftId) => const AsyncData(null);

  Future<void> cancel() async {
    state = const AsyncLoading();
    final client = ref.read(supabaseClientProvider);
    if (client == null) {
      state = AsyncError(_notConfiguredFailure, StackTrace.current);
      return;
    }
    try {
      await client.functions.invoke(
        'cancel-google-subscription',
        body: {'recurringGiftId': recurringGiftId},
      );
      state = const AsyncData(null);
      ref.invalidate(recurringGiftsProvider);
    } on Object catch (e) {
      state = AsyncError(ExceptionMapper.toFailure(e), StackTrace.current);
    }
  }
}
