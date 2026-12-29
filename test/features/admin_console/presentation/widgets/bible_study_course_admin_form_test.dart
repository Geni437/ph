import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/bible_study_course_admin_form.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_course.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeBibleStudyRepository repository,
    BibleStudyCourse? existingCourse,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [bibleStudyRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: BibleStudyCourseAdminForm(
              existingCourse: existingCourse,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new course', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeBibleStudyRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Description (optional)'), findsOneWidget);
    expect(find.text('Sort order'), findsOneWidget);
    expect(find.text('Create Course'), findsOneWidget);
    expect(find.text('Published'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('a new course is a draft unless Published is switched on', (
    tester,
  ) async {
    final repository = FakeBibleStudyRepository();
    await tester.pumpWidget(wrap(repository: repository));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Title'),
            matching: find.byType(TextFormField),
          )
          .first,
      'Ready Study',
    );
    final toggle = find.widgetWithText(SwitchListTile, 'Published');
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create Course'));
    await tester.tap(find.text('Create Course'));
    await tester.pumpAndSettle();

    expect(repository.lastCourseSaveArgs?.data['is_published'], isTrue);
  });

  testWidgets('prefills fields when editing an existing course', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(repository: FakeBibleStudyRepository(), existingCourse: testCourse),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Published'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final titleField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Title'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(titleField.controller?.text, testCourse.title);
  });

  testWidgets(
    'shows a validation error when saving with no title',
    (tester) async {
      await tester.pumpWidget(wrap(repository: FakeBibleStudyRepository()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create Course'));
      await tester.tap(find.text('Create Course'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'creating a course calls onCreated with the created course, not onSaved',
    (tester) async {
      final repository = FakeBibleStudyRepository();
      BibleStudyCourse? created;
      var savedCalled = false;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bibleStudyRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: SingleChildScrollView(
                child: BibleStudyCourseAdminForm(
                  onSaved: () => savedCalled = true,
                  onCreated: (course) => created = course,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'New Study',
      );
      await tester.ensureVisible(find.text('Create Course'));
      await tester.tap(find.text('Create Course'));
      await tester.pumpAndSettle();

      expect(created?.title, 'New Study');
      expect(savedCalled, isFalse);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the course',
    (tester) async {
      final repository = FakeBibleStudyRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingCourse: testCourse,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this course?'), findsOneWidget);
      expect(repository.lastDeletedCourseId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedCourseId, testCourse.id);
      expect(savedCalled, isTrue);
    },
  );
}
