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

  testWidgets('renders the course title, description, and progress text', (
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
    expect(find.text(testCourse.description!), findsOneWidget);
    expect(find.text('1 of 3 lessons complete'), findsOneWidget);
  });

  testWidgets('shows zero of total when nothing is completed yet', (
    tester,
  ) async {
    const progress = CourseProgress(
      course: testCourse,
      totalLessons: 2,
      completedLessons: 0,
    );
    await tester.pumpWidget(wrap(progress, () {}));
    await tester.pumpAndSettle();

    expect(find.text('0 of 2 lessons complete'), findsOneWidget);
  });

  testWidgets('invokes onTap when tapped', (tester) async {
    var tapped = false;
    const progress = CourseProgress(
      course: testCourse,
      totalLessons: 2,
      completedLessons: 0,
    );
    await tester.pumpWidget(wrap(progress, () => tapped = true));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BibleStudyCourseTile));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
  });
}
