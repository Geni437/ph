import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/my_testimonies_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/testimony_form_view_model.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  testWidgets(
    'save with no id transitions AsyncLoading -> AsyncData, calls '
    'createTestimony, and re-fetches myTestimoniesProvider',
    (tester) async {
      final fakeRepository = FakeTestimonyTrackerRepository();
      final container = ProviderContainer(
        overrides: [
          testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myTestimoniesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(testimonyFormViewModelProvider.notifier)
          .save(description: 'A new testimony', isPublic: true);

      expect(
        container.read(testimonyFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(testimonyFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastCreatedUserId, 'u1');
      expect(fakeRepository.lastUpdatedId, isNull);
      expect(container.read(myTestimoniesProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id calls updateTestimony, not createTestimony', (
    tester,
  ) async {
    final fakeRepository = FakeTestimonyTrackerRepository();
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(testimonyFormViewModelProvider, (_, _) {});

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(testimonyFormViewModelProvider.notifier)
        .save(id: 't1', description: 'Edited testimony', isPublic: true);
    await tester.pumpAndSettle();

    expect(fakeRepository.lastUpdatedId, 't1');
    expect(fakeRepository.lastCreatedUserId, isNull);

    container.dispose();
    await tester.pump();
  });

  testWidgets('save transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeTestimonyTrackerRepository(
      failureToReturn: const Failure.server(message: 'Save failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(testimonyFormViewModelProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(testimonyFormViewModelProvider.notifier)
        .save(description: 'test', isPublic: true);
    await tester.pumpAndSettle();

    final state = container.read(testimonyFormViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
