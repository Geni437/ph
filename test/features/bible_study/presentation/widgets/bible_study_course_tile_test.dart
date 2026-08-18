import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/bible_study/domain/entities/course_progress.dart';
import 'package:kingdom_platform/features/bible_study/presentation/widgets/bible_study_course_tile.dart';

import '../../fakes/fake_bible_study_repository.dart';

void main() {
  Widget wrap(CourseProgress progress, VoidCallback onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: BibleStudyCourseTile(progress: progress, onTap: onTap),
      ),
    );
  }

  testWidgets('renders the course title and "Day X of Y" progress text', (
    tester,
  ) async {
    const progress = CourseProgress(
      course: testCourse,
      totalLessons: 3,
      completedLessons: 1,
    );
    await tester.pumpWidget(wrap(progress, () {}));
    await tester.pumpAndSettle();

    expect(find.text(testCourse.title), findsOneWidget);
    // One lesson done means the member is now on day 2.
    expect(find.text('Day 2 of 3'), findsOneWidget);
  });

  testWidgets('shows day 1 when nothing is completed yet', (tester) async {
    const progress = CourseProgress(
      course: testCourse,
      totalLessons: 2,
      completedLessons: 0,
    );
    await tester.pumpWidget(wrap(progress, () {}));
    await tester.pumpAndSettle();

    expect(find.text('Day 1 of 2'), findsOneWidget);
  });

  testWidgets('invokes onTap when Continue is tapped', (tester) async {
    var tapped = false;
    const progress = CourseProgress(
      course: testCourse,
      totalLessons: 2,
      completedLessons: 0,
    );
    await tester.pumpWidget(wrap(progress, () => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
