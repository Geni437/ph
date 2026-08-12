import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/growth_tracker/data/repositories/growth_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/entities/habit_log_date.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/providers/growth_habits_provider.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/providers/habit_progress_provider.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/providers/my_habit_log_dates_provider.dart';

import '../../fakes/fake_growth_tracker_repository.dart';

void main() {
  testWidgets(
    'combines habits and log dates into per-habit streak/checked state',
    (tester) async {
      final DateTime today = DateTime.now();
      final DateTime yesterday = today.subtract(const Duration(days: 1));
      final fakeRepository = FakeGrowthTrackerRepository()
        ..logDatesToReturn = [
          HabitLogDate(habitId: testGrowthHabit.id, date: today),
          HabitLogDate(habitId: testGrowthHabit.id, date: yesterday),
        ];
      final container = ProviderContainer(
        overrides: [
          growthTrackerRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )
        ..listen(growthHabitsProvider, (_, _) {})
        ..listen(myHabitLogDatesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final progress = container.read(habitProgressProvider);

      final habit1Progress = progress.firstWhere(
        (p) => p.habit.id == testGrowthHabit.id,
      );
      expect(habit1Progress.isCheckedToday, isTrue);
      expect(habit1Progress.currentStreak, 2);

      final habit2Progress = progress.firstWhere(
        (p) => p.habit.id == testGrowthHabit2.id,
      );
      expect(habit2Progress.isCheckedToday, isFalse);
      expect(habit2Progress.currentStreak, 0);
    },
  );
}
