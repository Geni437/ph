import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/domain/entities/admin_gift.dart';
import 'package:kingdom_platform/features/giving/domain/entities/admin_recurring_gift.dart';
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

final AdminGift testAdminGift = AdminGift(
  id: 'g1',
  memberName: 'Jane Doe',
  amountCents: 5000,
  currency: 'usd',
  status: GiftStatus.succeeded,
  createdAt: DateTime(2026, 1, 5),
  fundName: testFund.name,
);

final AdminRecurringGift testAdminRecurringGift = AdminRecurringGift(
  id: 'r1',
  memberName: 'Jane Doe',
  amountCents: 2500,
  currency: 'usd',
  interval: GivingInterval.monthly,
  status: RecurringGiftStatus.active,
  fundName: testFund.name,
);

/// Hand-written test double — same pattern as `FakeLiveChurchRepository`.
class FakeGivingRepository implements GivingRepository {
  FakeGivingRepository({this.failureToReturn});

  Failure? failureToReturn;
  ({String? id, Map<String, dynamic> data})? lastSaveArgs;
  String? lastDeletedFundId;
  Map<String, int> raisedTotalsToReturn = const {};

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

  @override
  Future<Result<List<AdminGift>>> getAllGifts() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testAdminGift]);
  }

  @override
  Future<Result<List<AdminRecurringGift>>> getAllRecurringGifts() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success([testAdminRecurringGift]);
  }

  @override
  Future<Result<List<Fund>>> getAllFunds() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testFund, testFund2]);
  }

  @override
  Future<Result<void>> createFund(Map<String, dynamic> data) async {
    lastSaveArgs = (id: null, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateFund(
    String fundId,
    Map<String, dynamic> data,
  ) async {
    lastSaveArgs = (id: fundId, data: data);
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<void>> deleteFund(String fundId) async {
    lastDeletedFundId = fundId;
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success(null);
  }

  @override
  Future<Result<Map<String, int>>> getFundRaisedTotals() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(raisedTotalsToReturn);
  }
}
