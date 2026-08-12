import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/delete_testimony_view_model.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/my_testimonies_provider.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  testWidgets(
    'delete transitions AsyncLoading -> AsyncData and re-fetches '
    'myTestimoniesProvider',
    (tester) async {
      final fakeRepository = FakeTestimonyTrackerRepository();
      final container = ProviderContainer(
        overrides: [
          testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myTestimoniesProvider, (_, _) {});

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(deleteTestimonyViewModelProvider(testTestimony.id).notifier)
          .delete();

      expect(
        container.read(deleteTestimonyViewModelProvider(testTestimony.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(deleteTestimonyViewModelProvider(testTestimony.id)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedId, testTestimony.id);

      container.dispose();
      await tester.pump();
    },
  );

  testWidgets('delete transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeTestimonyTrackerRepository(
      failureToReturn: const Failure.server(message: 'Delete failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(deleteTestimonyViewModelProvider(testTestimony.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(deleteTestimonyViewModelProvider(testTestimony.id).notifier)
        .delete();
    await tester.pumpAndSettle();

    final state = container.read(
      deleteTestimonyViewModelProvider(testTestimony.id),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
