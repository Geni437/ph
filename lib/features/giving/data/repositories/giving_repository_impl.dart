import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/admin_gift.dart';
import '../../domain/entities/admin_recurring_gift.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/gift.dart';
import '../../domain/entities/recurring_gift.dart';
import '../../domain/repositories/giving_repository.dart';
import '../datasources/giving_remote_datasource.dart';

part 'giving_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class GivingRepositoryImpl implements GivingRepository {
  GivingRepositoryImpl(this._dataSource);

  final GivingRemoteDataSource? _dataSource;

  @override
  Future<Result<List<Fund>>> getFunds() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getFundRows();
      return Result.success(rows.map(_fundFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Gift>>> getGiftHistory(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getGiftHistoryRows(userId);
      return Result.success(rows.map(_giftFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<RecurringGift>>> getRecurringGifts(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getRecurringGiftRows(userId);
      return Result.success(rows.map(_recurringGiftFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<AdminGift>>> getAllGifts() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllGiftRows();
      return Result.success(rows.map(_adminGiftFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<AdminRecurringGift>>> getAllRecurringGifts() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllRecurringGiftRows();
      return Result.success(rows.map(_adminRecurringGiftFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<Fund>>> getAllFunds() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getAllFundRows();
      return Result.success(rows.map(_fundFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> createFund(Map<String, dynamic> data) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.insertFund(data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> updateFund(
    String fundId,
    Map<String, dynamic> data,
  ) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.updateFundRow(fundId, data);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteFund(String fundId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      await ds.deleteFundRow(fundId);
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<Map<String, int>>> getFundRaisedTotals() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getFundRaisedTotalsRows();
      return Result.success({
        for (final row in rows)
          row['fund_id'] as String: (row['raised_cents'] as num).toInt(),
      });
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  Fund _fundFromRow(Map<String, dynamic> row) {
    return Fund(
      id: row['id'] as String,
      name: row['name'] as String,
      description: row['description'] as String?,
      imageUrl: row['image_url'] as String?,
      isActive: row['is_active'] as bool? ?? true,
      sortOrder: row['sort_order'] as int? ?? 0,
      goalAmountCents: row['goal_amount_cents'] as int?,
      campaignEndsAt: row['campaign_ends_at'] == null
          ? null
          : DateTime.parse(row['campaign_ends_at'] as String),
    );
  }

  Gift _giftFromRow(Map<String, dynamic> row) {
    final fund = row['funds'] as Map<String, dynamic>?;
    return Gift(
      id: row['id'] as String,
      amountCents: row['amount_cents'] as int,
      currency: row['currency'] as String,
      status: GiftStatus.fromRaw(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      fundId: row['fund_id'] as String,
      fundName: fund?['name'] as String?,
      recurringGiftId: row['recurring_gift_id'] as String?,
    );
  }

  RecurringGift _recurringGiftFromRow(Map<String, dynamic> row) {
    final fund = row['funds'] as Map<String, dynamic>?;
    return RecurringGift(
      id: row['id'] as String,
      amountCents: row['amount_cents'] as int,
      currency: row['currency'] as String,
      interval: GivingInterval.fromRaw(row['interval'] as String),
      status: RecurringGiftStatus.fromRaw(row['status'] as String),
      fundId: row['fund_id'] as String,
      fundName: fund?['name'] as String?,
    );
  }

  AdminGift _adminGiftFromRow(Map<String, dynamic> row) {
    final fund = row['funds'] as Map<String, dynamic>?;
    final profile = row['profiles'] as Map<String, dynamic>?;
    return AdminGift(
      id: row['id'] as String,
      memberName: profile?['display_name'] as String? ?? 'Member',
      amountCents: row['amount_cents'] as int,
      currency: row['currency'] as String,
      status: GiftStatus.fromRaw(row['status'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      fundName: fund?['name'] as String?,
    );
  }

  AdminRecurringGift _adminRecurringGiftFromRow(Map<String, dynamic> row) {
    final fund = row['funds'] as Map<String, dynamic>?;
    final profile = row['profiles'] as Map<String, dynamic>?;
    return AdminRecurringGift(
      id: row['id'] as String,
      memberName: profile?['display_name'] as String? ?? 'Member',
      amountCents: row['amount_cents'] as int,
      currency: row['currency'] as String,
      interval: GivingInterval.fromRaw(row['interval'] as String),
      status: RecurringGiftStatus.fromRaw(row['status'] as String),
      fundName: fund?['name'] as String?,
    );
  }
}

@riverpod
GivingRepository givingRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return GivingRepositoryImpl(
    client == null ? null : GivingRemoteDataSource(client),
  );
}
