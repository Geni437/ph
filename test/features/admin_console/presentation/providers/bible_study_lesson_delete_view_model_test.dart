import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_bible_study_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/bible_study_lesson_delete_view_model.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'delete removes the lesson and re-fetches adminBibleStudyLessonsProvider',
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
          .read(bibleStudyLessonDeleteViewModelProvider('l1').notifier)
          .delete();

      expect(
        container.read(bibleStudyLessonDeleteViewModelProvider('l1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(bibleStudyLessonDeleteViewModelProvider('l1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedLessonId, 'l1');
      expect(container.read(adminBibleStudyLessonsProvider).value, isNotNull);
    },
  );
}
