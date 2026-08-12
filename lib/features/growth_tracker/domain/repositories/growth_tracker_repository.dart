import '../../../../core/error/result.dart';
import '../entities/growth_habit.dart';
import '../entities/habit_log_date.dart';

/// One repository — checking in is still just reads/writes on two
/// small tables, no external service involved, the same shape every
/// prior phase's repository used.
abstract class GrowthTrackerRepository {
  /// The shared, admin-managed habit catalog.
  Future<Result<List<GrowthHabit>>> getHabits();

  /// Every `(habitId, date)` the signed-in member has ever checked
  /// off, across all habits in one fetch — avoids one query per habit.
  Future<Result<List<HabitLogDate>>> getMyLogDates(String userId);

  /// Inserts a check-in row if [checked], deletes it if not — a
  /// toggle, not a status field (see `ARCHITECTURE_SUMMARY.md` for why
  /// this differs from Prayer Wall's one-directional reactions).
  Future<Result<void>> setCheckedIn({
    required String userId,
    required String habitId,
    required DateTime date,
    required bool checked,
  });
}
