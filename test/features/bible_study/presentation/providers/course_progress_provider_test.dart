import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/bible_study_courses_provider.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/bible_study_lessons_provider.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/course_progress_provider.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/my_completed_lesson_ids_provider.dart';

import '../../fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'combines courses, lessons, and completed ids into per-course totals',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository()
        ..completedIdsToReturn = {testLesson1.id};
      final container = ProviderContainer(
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )
        ..listen(bibleStudyCoursesProvider, (_, _) {})
        ..listen(bibleStudyLessonsProvider, (_, _) {})
        ..listen(myCompletedLessonIdsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final progress = container.read(courseProgressProvider);

      final courseProgress = progress.firstWhere(
        (p) => p.course.id == testCourse.id,
      );
      expect(courseProgress.totalLessons, 2);
      expect(courseProgress.completedLessons, 1);
    },
  );

  testWidgets('reports zero completed when nothing has been checked off', (
    tester,
  ) async {
    final fakeRepository = FakeBibleStudyRepository();
    final container = ProviderContainer(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )
      ..listen(bibleStudyCoursesProvider, (_, _) {})
      ..listen(bibleStudyLessonsProvider, (_, _) {})
      ..listen(myCompletedLessonIdsProvider, (_, _) {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    final progress = container.read(courseProgressProvider);

    expect(progress.single.completedLessons, 0);
    expect(progress.single.totalLessons, 2);
  });
}
