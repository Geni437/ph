import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/bible_study_lesson_admin_form.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

const String _dayTitleLabel = 'Day Title (internal label, not shown to members)';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeBibleStudyRepository repository,
    BibleStudyLesson? existingLesson,
    int dayNumber = 1,
    int sortOrder = 0,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [bibleStudyRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BibleStudyLessonAdminForm(
              courseId: 'c1',
              existingLesson: existingLesson,
              dayNumber: dayNumber,
              sortOrder: sortOrder,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new day', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeBibleStudyRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text(_dayTitleLabel), findsOneWidget);
    expect(find.text('Devotional'), findsOneWidget);
    expect(find.text('Supporting Scripture (optional)'), findsOneWidget);
    expect(find.text('Add Day'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing day', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeBibleStudyRepository(),
        existingLesson: testLesson1,
        sortOrder: testLesson1.sortOrder,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final titleField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, _dayTitleLabel),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(titleField.controller?.text, testLesson1.title);
  });

  testWidgets(
    'shows a validation error when saving with no title',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeBibleStudyRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add Day'));
      await tester.tap(find.text('Add Day'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'entering a title and body saves with the fixed courseId and sortOrder',
    (tester) async {
      final repository = FakeBibleStudyRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          sortOrder: 2,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, _dayTitleLabel),
              matching: find.byType(TextFormField),
            )
            .first,
        'Who Is God?',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Devotional'),
              matching: find.byType(TextFormField),
            )
            .first,
        'God is the eternal Creator.',
      );
      await tester.ensureVisible(find.text('Add Day'));
      await tester.tap(find.text('Add Day'));
      await tester.pumpAndSettle();

      expect(repository.lastLessonSaveArgs?.id, isNull);
      expect(repository.lastLessonSaveArgs?.data['course_id'], 'c1');
      expect(repository.lastLessonSaveArgs?.data['sort_order'], 2);
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the day',
    (tester) async {
      final repository = FakeBibleStudyRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingLesson: testLesson1,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this day?'), findsOneWidget);
      expect(repository.lastDeletedLessonId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedLessonId, testLesson1.id);
      expect(savedCalled, isTrue);
    },
  );
}
