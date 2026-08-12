import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/approve_testimony_view_model.dart';
import 'package:kingdom_platform/features/testimony_tracker/presentation/providers/testimonies_for_review_provider.dart';

import '../../fakes/fake_testimony_tracker_repository.dart';

void main() {
  testWidgets(
    'approve transitions AsyncLoading -> AsyncData and re-fetches '
    'testimoniesForReviewProvider',
    (tester) async {
      final fakeRepository = FakeTestimonyTrackerRepository();
      final container = ProviderContainer(
        overrides: [
          testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(testimoniesForReviewProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getTestimoniesForReviewCallCount, 1);

      final future = container
          .read(
            approveTestimonyViewModelProvider(
              testPendingCommunityTestimony.id,
            ).notifier,
          )
          .approve();

      expect(
        container.read(
          approveTestimonyViewModelProvider(testPendingCommunityTestimony.id),
        ),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(
          approveTestimonyViewModelProvider(testPendingCommunityTestimony.id),
        ),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastApprovedId, testPendingCommunityTestimony.id);
      expect(fakeRepository.getTestimoniesForReviewCallCount, 2);
    },
  );

  testWidgets('approve transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeTestimonyTrackerRepository(
      failureToReturn: const Failure.server(message: 'Approve failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        testimonyTrackerRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(
      approveTestimonyViewModelProvider(testPendingCommunityTestimony.id),
      (_, _) {},
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(
          approveTestimonyViewModelProvider(
            testPendingCommunityTestimony.id,
          ).notifier,
        )
        .approve();
    await tester.pumpAndSettle();

    final state = container.read(
      approveTestimonyViewModelProvider(testPendingCommunityTestimony.id),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
