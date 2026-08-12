import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/growth_tracker/data/repositories/growth_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/providers/check_in_view_model.dart';
import 'package:kingdom_platform/features/growth_tracker/presentation/providers/my_habit_log_dates_provider.dart';

import '../../fakes/fake_growth_tracker_repository.dart';

void main() {
  testWidgets(
    'setCheckedIn(checked: true) transitions AsyncLoading -> AsyncData and '
    'updates myHabitLogDatesProvider',
    (tester) async {
      final fakeRepository = FakeGrowthTrackerRepository();
      final container = ProviderContainer(
        overrides: [
          growthTrackerRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myHabitLogDatesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(myHabitLogDatesProvider).value, isEmpty);

      final future = container
          .read(checkInViewModelProvider(testGrowthHabit.id).notifier)
          .setCheckedIn(checked: true);

      expect(
        container.read(checkInViewModelProvider(testGrowthHabit.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(checkInViewModelProvider(testGrowthHabit.id)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastCheckInArgs?.checked, isTrue);
      expect(fakeRepository.lastCheckInArgs?.habitId, testGrowthHabit.id);
      expect(container.read(myHabitLogDatesProvider).value, hasLength(1));
    },
  );

  testWidgets('setCheckedIn transitions to AsyncError on failure', (
    tester,
  ) async {
    final fakeRepository = FakeGrowthTrackerRepository(
      failureToReturn: const Failure.server(message: 'Check-in failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        growthTrackerRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(checkInViewModelProvider(testGrowthHabit.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(checkInViewModelProvider(testGrowthHabit.id).notifier)
        .setCheckedIn(checked: true);
    await tester.pumpAndSettle();

    final state = container.read(checkInViewModelProvider(testGrowthHabit.id));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
