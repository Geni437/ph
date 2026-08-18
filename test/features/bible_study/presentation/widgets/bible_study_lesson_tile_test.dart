import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';
import 'package:kingdom_platform/features/bible_study/presentation/widgets/bible_study_lesson_tile.dart';

import '../../fakes/fake_bible_study_repository.dart';

void main() {
  Widget wrap(BibleStudyLesson lesson, {required bool isCompleted}) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: BibleStudyLessonTile(
          lesson: lesson,
          isCompleted: isCompleted,
          onTap: () {},
        ),
      ),
    );
  }

  testWidgets('renders the lesson title and scripture reference', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testLesson1, isCompleted: false));
    await tester.pumpAndSettle();

    expect(find.text(testLesson1.title), findsOneWidget);
    expect(find.text(testLesson1.scriptureReference!), findsOneWidget);
  });

  testWidgets('omits the scripture reference row when there is none', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testLesson2, isCompleted: false));
    await tester.pumpAndSettle();

    expect(find.text(testLesson2.title), findsOneWidget);
  });

  testWidgets('shows a filled check icon only when completed', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testLesson1, isCompleted: true));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
  });

  testWidgets('shows an unchecked icon when not completed', (tester) async {
    await tester.pumpWidget(wrap(testLesson1, isCompleted: false));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('a null onTap shows a lock icon and ignores taps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: BibleStudyLessonTile(
            lesson: testLesson1,
            isCompleted: false,
            onTap: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);

    // Should not throw even though there's nothing listening for the tap.
    await tester.tap(find.byType(BibleStudyLessonTile));
    await tester.pumpAndSettle();
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BibleStudyLessonTile(
            lesson: testLesson1,
            isCompleted: false,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BibleStudyLessonTile));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
