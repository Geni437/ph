import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_bible_study_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/bible_study_course_form_view_model.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a course and re-fetches '
    'adminBibleStudyCoursesProvider',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository();
      final container = ProviderContainer(
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminBibleStudyCoursesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(bibleStudyCourseFormViewModelProvider.notifier)
          .save(data: {'title': 'New Course'});

      expect(
        container.read(bibleStudyCourseFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(bibleStudyCourseFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastCourseSaveArgs?.id, isNull);
      expect(fakeRepository.lastCourseSaveArgs?.data['title'], 'New Course');
      expect(container.read(adminBibleStudyCoursesProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing course', (tester) async {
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
        .read(bibleStudyCourseFormViewModelProvider.notifier)
        .save(id: 'c1', data: {'title': 'Edited'});

    expect(fakeRepository.lastCourseSaveArgs?.id, 'c1');
    expect(fakeRepository.lastCourseSaveArgs?.data['title'], 'Edited');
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
        .read(bibleStudyCourseFormViewModelProvider.notifier)
        .save(data: {'title': 'New Course'});

    expect(
      container.read(bibleStudyCourseFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
