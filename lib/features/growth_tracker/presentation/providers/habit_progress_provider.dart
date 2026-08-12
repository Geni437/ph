import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/habit_progress.dart';
import '../../domain/utils/calculate_streak.dart';
import 'growth_habits_provider.dart';
import 'my_habit_log_dates_provider.dart';

part 'habit_progress_provider.g.dart';

/// Pure derived provider — combines the two already-fetched lists into
/// one per-habit view, the same "derive from already-fetched lists"
/// shape `filteredMinistriesProvider` uses rather than a bespoke
/// joined query.
@riverpod
List<HabitProgress> habitProgress(Ref ref) {
  final habits = ref.watch(growthHabitsProvider).value ?? const [];
  final logDates = ref.watch(myHabitLogDatesProvider).value ?? const [];
  final DateTime today = DateTime.now();

  return habits.map((habit) {
    final Set<DateTime> checkedDates = logDates
        .where((log) => log.habitId == habit.id)
        .map((log) => log.date)
        .toSet();
    final bool isCheckedToday = checkedDates.any(
      (date) =>
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day,
    );
    return HabitProgress(
      habit: habit,
      isCheckedToday: isCheckedToday,
      currentStreak: calculateStreak(checkedDates, today),
    );
  }).toList();
}
