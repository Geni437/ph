import 'package:freezed_annotation/freezed_annotation.dart';

import 'growth_habit.dart';

part 'habit_progress.freezed.dart';

/// The presentation-ready combination of one habit with the signed-in
/// member's own log data — built client-side from `growthHabitsProvider`
/// and `myHabitLogDatesProvider` via `calculateStreak`, the same
/// "derive from already-fetched lists" shape `filteredMinistriesProvider`
/// uses, rather than a bespoke joined query.
@freezed
sealed class HabitProgress with _$HabitProgress {
  const factory HabitProgress({
    required GrowthHabit habit,
    required bool isCheckedToday,
    required int currentStreak,
  }) = _HabitProgress;
}
