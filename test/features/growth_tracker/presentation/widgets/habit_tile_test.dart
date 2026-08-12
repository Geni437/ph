import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/growth_tracker/data/repositories/growth_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/growth_tracker/domain/entities/habit_progress.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/widgets/habit_tile.dart';

import '../../fakes/fake_growth_tracker_repository.dart';

void main() {
  Widget wrap(FakeGrowthTrackerRepository repository, HabitProgress progress) {
    return ProviderScope(
      overrides: [
        growthTrackerRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: HabitTile(progress: progress)),
      ),
    );
  }

  testWidgets('renders the habit name, description, and streak text', (
    tester,
  ) async {
    const progress = HabitProgress(
      habit: testGrowthHabit,
      isCheckedToday: false,
      currentStreak: 0,
    );
    await tester.pumpWidget(wrap(FakeGrowthTrackerRepository(), progress));
    await tester.pumpAndSettle();

    expect(find.text(testGrowthHabit.name), findsOneWidget);
    expect(find.text(testGrowthHabit.description!), findsOneWidget);
    expect(find.text('Start your streak today'), findsOneWidget);
  });

  testWidgets('shows the streak count when greater than 0', (tester) async {
    const progress = HabitProgress(
      habit: testGrowthHabit,
      isCheckedToday: true,
      currentStreak: 5,
    );
    await tester.pumpWidget(wrap(FakeGrowthTrackerRepository(), progress));
    await tester.pumpAndSettle();

    expect(find.text('5-day streak'), findsOneWidget);
  });

  testWidgets('the checkbox reflects isCheckedToday', (tester) async {
    const progress = HabitProgress(
      habit: testGrowthHabit,
      isCheckedToday: true,
      currentStreak: 1,
    );
    await tester.pumpWidget(wrap(FakeGrowthTrackerRepository(), progress));
    await tester.pumpAndSettle();

    final Checkbox checkbox = tester.widget(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });

  testWidgets('tapping the checkbox calls setCheckedIn on the repository', (
    tester,
  ) async {
    final repository = FakeGrowthTrackerRepository();
    const progress = HabitProgress(
      habit: testGrowthHabit,
      isCheckedToday: false,
      currentStreak: 0,
    );
    await tester.pumpWidget(wrap(repository, progress));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(repository.lastCheckInArgs?.checked, isTrue);
    expect(repository.lastCheckInArgs?.habitId, testGrowthHabit.id);
  });
}
