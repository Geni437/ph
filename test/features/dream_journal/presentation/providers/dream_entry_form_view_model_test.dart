import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/dream_entry_form_view_model.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/my_dream_entries_provider.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  testWidgets(
    'save with no id transitions AsyncLoading -> AsyncData, calls '
    'createEntry, and re-fetches myDreamEntriesProvider',
    (tester) async {
      final fakeRepository = FakeDreamJournalRepository();
      final container = ProviderContainer(
        overrides: [
          dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myDreamEntriesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(dreamEntryFormViewModelProvider.notifier)
          .save(
            description: 'A new dream',
            dreamDate: DateTime(2026, 8, 11),
            isShared: false,
          );

      expect(
        container.read(dreamEntryFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(dreamEntryFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastCreatedUserId, 'u1');
      expect(fakeRepository.lastUpdatedId, isNull);
      expect(container.read(myDreamEntriesProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id calls updateEntry, not createEntry', (
    tester,
  ) async {
    final fakeRepository = FakeDreamJournalRepository();
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(dreamEntryFormViewModelProvider, (_, _) {});

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container.read(dreamEntryFormViewModelProvider.notifier).save(
      id: 'd1',
      description: 'Edited dream',
      dreamDate: DateTime(2026, 8, 11),
      isShared: false,
    );
    await tester.pumpAndSettle();

    expect(fakeRepository.lastUpdatedId, 'd1');
    expect(fakeRepository.lastCreatedUserId, isNull);

    container.dispose();
    await tester.pump();
  });

  testWidgets('save transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeDreamJournalRepository(
      failureToReturn: const Failure.server(message: 'Save failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(dreamEntryFormViewModelProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(dreamEntryFormViewModelProvider.notifier)
        .save(
          description: 'test',
          dreamDate: DateTime(2026, 8, 11),
          isShared: false,
        );
    await tester.pumpAndSettle();

    final state = container.read(dreamEntryFormViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
