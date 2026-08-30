import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/scripture_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/bible_study_lesson.dart';
import 'package:kingdom_platform/features/bible_study/presentation/screens/lesson_step_args.dart';
import 'package:kingdom_platform/features/bible_study/presentation/screens/scripture_screen.dart';

import '../../fakes/fake_bible_study_repository.dart';
import '../../fakes/fake_scripture_repository.dart';

void main() {
  final twoCitationLesson = BibleStudyLesson(
    id: 'l-multi',
    courseId: testCourse.id,
    title: 'Day 1',
    body: 'Devotional body.',
    sortOrder: 0,
    scriptureReference: 'John 3:16; Romans 5:8',
  );

  Widget wrap(BibleStudyLesson lesson, {FakeScriptureRepository? repository}) {
    return ProviderScope(
      overrides: [
        scriptureRepositoryProvider.overrideWithValue(
          repository ?? FakeScriptureRepository(),
        ),
        bibleStudyRepositoryProvider.overrideWithValue(
          FakeBibleStudyRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: ScriptureScreen(
          args: LessonStepArgs(
            course: testCourse,
            lesson: lesson,
            dayNumber: 1,
            totalDays: 1,
          ),
        ),
      ),
    );
  }

  testWidgets('a single citation shows no progress label and "Continue"', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(testLesson1));
    await tester.pumpAndSettle();

    expect(find.textContaining('Scripture 1 of'), findsNothing);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets(
    'multiple citations: shows progress, fetches only the current one, '
    'and "Next" advances to the next citation without finishing the day',
    (tester) async {
      final fakeScripture = FakeScriptureRepository();
      await tester.pumpWidget(wrap(twoCitationLesson, repository: fakeScripture));
      await tester.pumpAndSettle();

      expect(find.text('Scripture 1 of 2'), findsOneWidget);
      expect(find.text('JOHN 3:16'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(fakeScripture.requestedReferences, ['John 3:16']);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Scripture 2 of 2'), findsOneWidget);
      expect(find.text('ROMANS 5:8'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(fakeScripture.requestedReferences, ['John 3:16', 'Romans 5:8']);
    },
  );

  testWidgets('Back on the second citation returns to the first', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(twoCitationLesson));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Scripture 2 of 2'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Scripture 1 of 2'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
