import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/entities/growth_habit.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/entities/habit_log_date.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/repositories/growth_tracker_repository.dart';

const GrowthHabit testGrowthHabit = GrowthHabit(
  id: 'h1',
  name: 'Bible Reading',
  description: 'Spend time reading Scripture today.',
);

const GrowthHabit testGrowthHabit2 = GrowthHabit(id: 'h2', name: 'Prayer');

/// Hand-written test double — same pattern as
/// `FakePrayerWallRepository`.
class FakeGrowthTrackerRepository implements GrowthTrackerRepository {
  FakeGrowthTrackerRepository({this.failureToReturn});

  Failure? failureToReturn;
  List<HabitLogDate> logDatesToReturn = [];
  ({String userId, String habitId, DateTime date, bool checked})?
  lastCheckInArgs;

  @override
  Future<Result<List<GrowthHabit>>> getHabits() async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return const Result.success([testGrowthHabit, testGrowthHabit2]);
  }

  @override
  Future<Result<List<HabitLogDate>>> getMyLogDates(String userId) async {
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    return Result.success(logDatesToReturn);
  }

  @override
  Future<Result<void>> setCheckedIn({
    required String userId,
    required String habitId,
    required DateTime date,
    required bool checked,
  }) async {
    lastCheckInArgs = (
      userId: userId,
      habitId: habitId,
      date: date,
      checked: checked,
    );
    final failure = failureToReturn;
    if (failure != null) return Result.failure(failure);
    if (checked) {
      logDatesToReturn = [
        ...logDatesToReturn,
        HabitLogDate(habitId: habitId, date: date),
      ];
    } else {
      logDatesToReturn = logDatesToReturn
          .where(
            (log) =>
                !(log.habitId == habitId &&
                    log.date.year == date.year &&
                    log.date.month == date.month &&
                    log.date.day == date.day),
          )
          .toList();
    }
    return const Result.success(null);
  }
}
