import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_bible_study_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/bible_study_lesson_form_view_model.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a lesson and re-fetches '
    'adminBibleStudyLessonsProvider',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository();
      final container = ProviderContainer(
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminBibleStudyLessonsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(bibleStudyLessonFormViewModelProvider.notifier)
          .save(data: {'title': 'New Lesson', 'course_id': 'c1'});

      expect(
        container.read(bibleStudyLessonFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(bibleStudyLessonFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastLessonSaveArgs?.id, isNull);
      expect(fakeRepository.lastLessonSaveArgs?.data['title'], 'New Lesson');
      expect(container.read(adminBibleStudyLessonsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing lesson', (tester) async {
    final fakeRepository = FakeBibleStudyRepository();
    final container = ProviderContainer(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(bibleStudyLessonFormViewModelProvider.notifier)
        .save(id: 'l1', data: {'title': 'Edited', 'course_id': 'c1'});

    expect(fakeRepository.lastLessonSaveArgs?.id, 'l1');
    expect(fakeRepository.lastLessonSaveArgs?.data['title'], 'Edited');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeBibleStudyRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(bibleStudyLessonFormViewModelProvider.notifier)
        .save(data: {'title': 'New Lesson', 'course_id': 'c1'});

    expect(
      container.read(bibleStudyLessonFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
