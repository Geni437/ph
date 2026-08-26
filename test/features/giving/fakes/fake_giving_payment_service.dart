import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/domain/entities/paypal_checkout.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/domain/repositories/giving_payment_service.dart';

const PaypalCheckout testCheckout = PaypalCheckout(
  id: 'order-1',
  approveUrl: 'https://paypal.com/checkoutnow?token=order-1',
);

/// Hand-written test double — lets `GivingViewModel` tests decide
/// success/failure per call without exercising real Supabase Edge
/// Functions or a WebView.
class FakeGivingPaymentService implements GivingPaymentService {
  FakeGivingPaymentService({this.failureToReturn});

  Failure? failureToReturn;
  int createOneTimeCallCount = 0;
  int captureOneTimeCallCount = 0;
  int createRecurringCallCount = 0;
  int confirmRecurringCallCount = 0;
  int cancelCallCount = 0;

  @override
  Future<Result<PaypalCheckout>> createOneTimeCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    createOneTimeCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(testCheckout);
  }

  @override
  Future<Result<void>> captureOneTimeCheckout(String orderId) async {
    captureOneTimeCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<PaypalCheckout>> createRecurringCheckout({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    createRecurringCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(testCheckout);
  }

  @override
  Future<Result<void>> confirmRecurringCheckout(String subscriptionId) async {
    confirmRecurringCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> cancelRecurringGift(String recurringGiftId) async {
    cancelCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }
}
