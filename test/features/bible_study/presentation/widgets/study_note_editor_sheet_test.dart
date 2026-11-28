import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/study_note_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/study_note.dart';
import 'package:kingdom_platform/features/bible_study/presentation/widgets/study_note_editor_sheet.dart';

import '../../fakes/fake_study_note_repository.dart';

void main() {
  Widget wrap(FakeStudyNoteRepository repository) {
    return ProviderScope(
      overrides: [
        studyNoteRepositoryProvider.overrideWithValue(repository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () =>
                    StudyNoteEditorSheet.show(context, lessonId: 'lesson-1'),
                child: const Text('Open notes'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows "No notes yet." when empty, then adding a note lists it', (
    tester,
  ) async {
    final repository = FakeStudyNoteRepository();
    await tester.pumpWidget(wrap(repository));

    await tester.tap(find.text('Open notes'));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Grateful for this reading.');
    await tester.tap(find.text('Save Note'));
    await tester.pumpAndSettle();

    expect(repository.notes, hasLength(1));
    expect(repository.notes.single.lessonId, 'lesson-1');
    expect(find.text('Grateful for this reading.'), findsOneWidget);
    expect(find.text('No notes yet.'), findsNothing);
  });

  testWidgets('deleting a note removes it from the list', (tester) async {
    final repository = FakeStudyNoteRepository()
      ..notes.add(
        StudyNote(
          id: 'n1',
          lessonId: 'lesson-1',
          noteText: 'Existing note.',
          createdAt: DateTime(2026),
        ),
      );
    await tester.pumpWidget(wrap(repository));

    await tester.tap(find.text('Open notes'));
    await tester.pumpAndSettle();

    expect(find.text('Existing note.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(repository.notes, isEmpty);
    expect(find.text('Existing note.'), findsNothing);
  });
}
