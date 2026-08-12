import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/providers/my_dream_entries_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository entries', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(
          FakeDreamJournalRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myDreamEntriesProvider);

    expect(state.value, [testDreamEntry]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(
          FakeDreamJournalRepository(failureToReturn: const Failure.unexpected()),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );

    final state = await settled(tester, container, myDreamEntriesProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
