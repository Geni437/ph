import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/exception_mapper.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../domain/entities/growth_habit.dart';
import '../../domain/entities/habit_log_date.dart';
import '../../domain/repositories/growth_tracker_repository.dart';
import '../datasources/growth_tracker_remote_datasource.dart';

part 'growth_tracker_repository_impl.g.dart';

const Failure _notConfiguredFailure = Failure.network(
  message: 'Backend is not configured.',
);

class GrowthTrackerRepositoryImpl implements GrowthTrackerRepository {
  GrowthTrackerRepositoryImpl(this._dataSource);

  final GrowthTrackerRemoteDataSource? _dataSource;

  @override
  Future<Result<List<GrowthHabit>>> getHabits() async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getHabitRows();
      return Result.success(rows.map(_growthHabitFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<List<HabitLogDate>>> getMyLogDates(String userId) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      final rows = await ds.getMyLogRows(userId);
      return Result.success(rows.map(_habitLogDateFromRow).toList());
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  @override
  Future<Result<void>> setCheckedIn({
    required String userId,
    required String habitId,
    required DateTime date,
    required bool checked,
  }) async {
    final ds = _dataSource;
    if (ds == null) return const Result.failure(_notConfiguredFailure);
    try {
      if (checked) {
        await ds.insertCheckIn(userId: userId, habitId: habitId, date: date);
      } else {
        await ds.deleteCheckIn(userId: userId, habitId: habitId, date: date);
      }
      return const Result.success(null);
    } on Object catch (e) {
      return Result.failure(ExceptionMapper.toFailure(e));
    }
  }

  GrowthHabit _growthHabitFromRow(Map<String, dynamic> row) {
    return GrowthHabit(
      id: row['id'] as String,
      name: row['name'] as String,
      description: row['description'] as String?,
    );
  }

  HabitLogDate _habitLogDateFromRow(Map<String, dynamic> row) {
    return HabitLogDate(
      habitId: row['habit_id'] as String,
      date: DateTime.parse(row['log_date'] as String),
    );
  }
}

@riverpod
GrowthTrackerRepository growthTrackerRepository(Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  return GrowthTrackerRepositoryImpl(
    client == null ? null : GrowthTrackerRemoteDataSource(client),
  );
}
