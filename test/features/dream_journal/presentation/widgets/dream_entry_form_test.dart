import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/dream_journal/data/repositories/dream_journal_repository_impl.dart';
import 'package:kingdom_platform/features/dream_journal/domain/entities/dream_entry.dart';
import 'package:kingdom_platform/features/dream_journal/presentation/widgets/dream_entry_form.dart';

import '../../fakes/fake_dream_journal_repository.dart';

void main() {
  Widget wrap({
    required FakeDreamJournalRepository repository,
    DreamEntry? existingEntry,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [
        dreamJournalRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: DreamEntryForm(
              existingEntry: existingEntry,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows a validation error when saving an empty description', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(repository: FakeDreamJournalRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Entry'));
    await tester.tap(find.text('Save Entry'));
    await tester.pumpAndSettle();

    expect(find.text('Please describe your dream.'), findsOneWidget);
  });

  testWidgets('no Delete button when creating a new entry', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeDreamJournalRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Delete Entry'), findsNothing);
  });

  testWidgets('shows a Delete button when editing an existing entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeDreamJournalRepository(),
        existingEntry: testDreamEntry,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete Entry'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets(
    'selecting a mood chip and saving creates an entry via the repository',
    (tester) async {
      final repository = FakeDreamJournalRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(repository: repository, onSaved: () => savedCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'Untitled',
      );
      final descriptionField = find.byType(TextFormField).at(1);
      await tester.enterText(descriptionField, 'I dreamed about the ocean.');
      await tester.tap(find.text('Peaceful'));
      await tester.ensureVisible(find.text('Save Entry'));
      await tester.tap(find.text('Save Entry'));
      await tester.pumpAndSettle();

      expect(repository.lastCreatedUserId, 'u1');
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the entry',
    (tester) async {
      final repository = FakeDreamJournalRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingEntry: testDreamEntry,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete Entry'));
      await tester.tap(find.text('Delete Entry'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this entry?'), findsOneWidget);
      expect(repository.lastDeletedId, isNull);

      // The destructive confirm action is an ElevatedButton, not the
      // TextButton an AlertDialog would use.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(repository.lastDeletedId, testDreamEntry.id);
      expect(savedCalled, isTrue);
    },
  );
}
