import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/domain/repositories/giving_payment_service.dart';

/// Hand-written test double — lets `GivingViewModel` tests decide
/// success/failure per call without exercising the real `flutter_stripe`
/// SDK or Supabase Edge Functions.
class FakeGivingPaymentService implements GivingPaymentService {
  FakeGivingPaymentService({this.failureToReturn});

  Failure? failureToReturn;
  int giveOnceCallCount = 0;
  int giveRecurringCallCount = 0;
  int cancelCallCount = 0;

  @override
  Future<Result<void>> giveOnce({
    required String fundId,
    required int amountCents,
    required String currency,
  }) async {
    giveOnceCallCount++;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> giveRecurring({
    required String fundId,
    required int amountCents,
    required String currency,
    required GivingInterval interval,
  }) async {
    giveRecurringCallCount++;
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
