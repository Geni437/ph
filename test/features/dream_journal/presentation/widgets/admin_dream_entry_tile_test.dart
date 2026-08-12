import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/widgets/admin_dream_entry_tile.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  Widget wrap(FakeDreamJournalRepository repository) {
    return ProviderScope(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('admin1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AdminDreamEntryTile(entry: testAdminDreamEntry),
        ),
      ),
    );
  }

  testWidgets('renders the requester name and dream description', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeDreamJournalRepository()));
    await tester.pumpAndSettle();

    expect(find.text(testAdminDreamEntry.requesterName), findsOneWidget);
    expect(find.text(testAdminDreamEntry.description), findsOneWidget);
  });

  testWidgets('tapping Send Reply with a real reply submits it', (
    tester,
  ) async {
    final repository = FakeDreamJournalRepository();
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'A helpful thought.');
    await tester.tap(find.text('Send Reply'));
    await tester.pumpAndSettle();

    expect(repository.lastReplyArgs?.reply, 'A helpful thought.');
    expect(repository.lastReplyArgs?.repliedBy, 'admin1');
  });

  testWidgets(
    'tapping Send Reply with an empty/whitespace reply does not submit',
    (tester) async {
      final repository = FakeDreamJournalRepository();
      await tester.pumpWidget(wrap(repository));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), '   ');
      await tester.tap(find.text('Send Reply'));
      await tester.pumpAndSettle();

      expect(repository.lastReplyArgs, isNull);
    },
  );
}
