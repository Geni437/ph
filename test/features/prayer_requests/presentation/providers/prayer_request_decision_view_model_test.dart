import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request_status.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/providers/prayer_request_decision_view_model.dart';
import 'package:kingdom_platform/features/prayer_requests/presentation/providers/prayer_requests_for_review_provider.dart';

import '../../fakes/fake_prayer_requests_repository.dart';

void main() {
  Future<ProviderContainer> buildSettledContainer(
    WidgetTester tester,
    FakePrayerRequestsRepository fakeRepository,
  ) async {
    final container = ProviderContainer(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
    )..listen(prayerRequestsForReviewProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'setStatus transitions AsyncLoading -> AsyncData and re-fetches '
    'prayerRequestsForReviewProvider',
    (tester) async {
      final fakeRepository = FakePrayerRequestsRepository();
      final container = await buildSettledContainer(tester, fakeRepository);
      addTearDown(container.dispose);

      expect(fakeRepository.getPrayerRequestsForReviewCallCount, 1);

      final future = container
          .read(prayerRequestDecisionViewModelProvider('pr1').notifier)
          .setStatus(PrayerRequestStatus.answered);

      expect(
        container.read(prayerRequestDecisionViewModelProvider('pr1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(prayerRequestDecisionViewModelProvider('pr1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastStatusArgs?.status, PrayerRequestStatus.answered);
      expect(fakeRepository.getPrayerRequestsForReviewCallCount, 2);
    },
  );

  testWidgets(
    'submitReply sends the trimmed reply and repliedBy, and re-fetches '
    'the review list',
    (tester) async {
      final fakeRepository = FakePrayerRequestsRepository();
      final container = await buildSettledContainer(tester, fakeRepository);
      addTearDown(container.dispose);

      await container
          .read(prayerRequestDecisionViewModelProvider('pr1').notifier)
          .submitReply('Praying for you.');
      await tester.pumpAndSettle();

      expect(fakeRepository.lastReplyArgs?.id, 'pr1');
      expect(fakeRepository.lastReplyArgs?.reply, 'Praying for you.');
      expect(fakeRepository.lastReplyArgs?.repliedBy, 'admin1');
      expect(fakeRepository.getPrayerRequestsForReviewCallCount, 2);
    },
  );

  testWidgets('setStatus transitions to AsyncError on failure', (
    tester,
  ) async {
    final fakeRepository = FakePrayerRequestsRepository(
      failureToReturn: const Failure.server(message: 'Decision failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        prayerRequestsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
    )..listen(prayerRequestDecisionViewModelProvider('pr1'), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(prayerRequestDecisionViewModelProvider('pr1').notifier)
        .setStatus(PrayerRequestStatus.praying);
    await tester.pumpAndSettle();

    final state = container.read(prayerRequestDecisionViewModelProvider('pr1'));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
