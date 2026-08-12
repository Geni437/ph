import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/domain/entities/fund.dart';
import 'package:kingdom_platform/features/giving/domain/entities/gift.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/domain/repositories/giving_repository.dart';

const Fund testFund = Fund(id: 'f1', name: 'Tithe');
const Fund testFund2 = Fund(id: 'f2', name: 'Missions');

final Gift testGift = Gift(
  id: 'g1',
  amountCents: 5000,
  currency: 'usd',
  status: GiftStatus.succeeded,
  createdAt: DateTime(2026, 1, 5),
  fundId: testFund.id,
  fundName: testFund.name,
);

final RecurringGift testRecurringGift = RecurringGift(
  id: 'r1',
  amountCents: 2500,
  currency: 'usd',
  interval: GivingInterval.monthly,
  status: RecurringGiftStatus.active,
  fundId: testFund.id,
  fundName: testFund.name,
);

/// Hand-written test double — same pattern as `FakeLiveChurchRepository`.
class FakeGivingRepository implements GivingRepository {
  FakeGivingRepository({this.failureToReturn});

  Failure? failureToReturn;

  @override
  Future<Result<List<Fund>>> getFunds() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testFund, testFund2]);
  }

  @override
  Future<Result<List<Gift>>> getGiftHistory(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testGift]);
  }

  @override
  Future<Result<List<RecurringGift>>> getRecurringGifts(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testRecurringGift]);
  }
}
