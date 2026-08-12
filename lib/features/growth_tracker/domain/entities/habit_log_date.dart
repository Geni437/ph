import 'package:freezed_annotation/freezed_annotation.dart';

part 'habit_log_date.freezed.dart';

/// One day the signed-in member checked off one habit. Plain and
/// narrow by design — `getMyLogDates` fetches every one of these
/// across all habits in a single query, and `calculateStreak` only
/// ever needs the bare date, not a full row.
@freezed
sealed class HabitLogDate with _$HabitLogDate {
  const factory HabitLogDate({
    required String habitId,
    required DateTime date,
  }) = _HabitLogDate;
}
