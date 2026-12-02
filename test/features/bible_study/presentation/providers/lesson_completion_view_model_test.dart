import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/lesson_completion_view_model.dart';
import 'package:kingdom_platform/features/bible_study/presentation/providers/my_completed_lesson_ids_provider.dart';

import '../../fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'setCompleted(completed: true) transitions AsyncLoading -> AsyncData '
    'and updates myCompletedLessonIdsProvider',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository();
      final container = ProviderContainer(
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myCompletedLessonIdsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(myCompletedLessonIdsProvider).value, isEmpty);

      final future = container
          .read(lessonCompletionViewModelProvider(testLesson1.id).notifier)
          .setCompleted(completed: true);

      expect(
        container.read(lessonCompletionViewModelProvider(testLesson1.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(lessonCompletionViewModelProvider(testLesson1.id)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastCompletionArgs?.completed, isTrue);
      expect(fakeRepository.lastCompletionArgs?.lessonId, testLesson1.id);
      expect(
        container.read(myCompletedLessonIdsProvider).value,
        {testLesson1.id},
      );
    },
  );

  testWidgets('setCompleted transitions to AsyncError on failure', (
    tester,
  ) async {
    final fakeRepository = FakeBibleStudyRepository(
      failureToReturn: const Failure.server(message: 'Update failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(lessonCompletionViewModelProvider(testLesson1.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(lessonCompletionViewModelProvider(testLesson1.id).notifier)
        .setCompleted(completed: true);
    await tester.pumpAndSettle();

    final state = container.read(
      lessonCompletionViewModelProvider(testLesson1.id),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });

  testWidgets(
    'setCompleted with no signed-in member ends in AsyncError, never stuck '
    'loading',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository();
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWith(
            (ref) => throw const Failure.unexpected(
              message: 'No signed-in user.',
            ),
          ),
        ],
      )..listen(lessonCompletionViewModelProvider(testLesson1.id), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );

      await container
          .read(lessonCompletionViewModelProvider(testLesson1.id).notifier)
          .setCompleted(completed: true);

      final state = container.read(
        lessonCompletionViewModelProvider(testLesson1.id),
      );
      expect(state.isLoading, isFalse);
      expect(state.hasError, isTrue);
      expect(fakeRepository.lastCompletionArgs, isNull);
    },
  );
}
