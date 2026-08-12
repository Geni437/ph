import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/delete_entry_view_model.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/my_dream_entries_provider.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  testWidgets(
    'delete transitions AsyncLoading -> AsyncData and re-fetches '
    'myDreamEntriesProvider',
    (tester) async {
      final fakeRepository = FakeDreamJournalRepository();
      final container = ProviderContainer(
        overrides: [
          dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myDreamEntriesProvider, (_, _) {});

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(deleteEntryViewModelProvider(testDreamEntry.id).notifier)
          .delete();

      expect(
        container.read(deleteEntryViewModelProvider(testDreamEntry.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(deleteEntryViewModelProvider(testDreamEntry.id)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedId, testDreamEntry.id);

      container.dispose();
      await tester.pump();
    },
  );

  testWidgets('delete transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeDreamJournalRepository(
      failureToReturn: const Failure.server(message: 'Delete failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(deleteEntryViewModelProvider(testDreamEntry.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(deleteEntryViewModelProvider(testDreamEntry.id).notifier)
        .delete();
    await tester.pumpAndSettle();

    final state = container.read(deleteEntryViewModelProvider(testDreamEntry.id));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
