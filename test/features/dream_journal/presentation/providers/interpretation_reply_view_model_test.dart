import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/interpretation_reply_view_model.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/shared_entries_for_review_provider.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  Future<ProviderContainer> buildSettledContainer(
    WidgetTester tester,
    FakeDreamJournalRepository fakeRepository,
  ) async {
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
    )..listen(sharedEntriesForReviewProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'submitReply transitions AsyncLoading -> AsyncData, sends repliedBy, '
    'and re-fetches sharedEntriesForReviewProvider',
    (tester) async {
      final fakeRepository = FakeDreamJournalRepository();
      final container = await buildSettledContainer(tester, fakeRepository);
      addTearDown(container.dispose);

      expect(fakeRepository.getSharedEntriesForReviewCallCount, 1);

      final future = container
          .read(
            interpretationReplyViewModelProvider(testAdminDreamEntry.id).notifier,
          )
          .submitReply('This dream may point to a season of change.');

      expect(
        container.read(
          interpretationReplyViewModelProvider(testAdminDreamEntry.id),
        ),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(
          interpretationReplyViewModelProvider(testAdminDreamEntry.id),
        ),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastReplyArgs?.repliedBy, 'admin1');
      expect(fakeRepository.getSharedEntriesForReviewCallCount, 2);
    },
  );

  testWidgets('submitReply transitions to AsyncError on failure', (
    tester,
  ) async {
    final fakeRepository = FakeDreamJournalRepository(
      failureToReturn: const Failure.server(message: 'Reply failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
    )..listen(
      interpretationReplyViewModelProvider(testAdminDreamEntry.id),
      (_, _) {},
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(interpretationReplyViewModelProvider(testAdminDreamEntry.id).notifier)
        .submitReply('reply');
    await tester.pumpAndSettle();

    final state = container.read(
      interpretationReplyViewModelProvider(testAdminDreamEntry.id),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
