import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_bible_study_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/bible_study_course_delete_view_model.dart';
import 'package:kingdom_platform/features/bible_study/data/repositories/bible_study_repository_impl.dart';

import '../../../bible_study/fakes/fake_bible_study_repository.dart';

void main() {
  testWidgets(
    'delete removes the course and re-fetches courses and lessons',
    (tester) async {
      final fakeRepository = FakeBibleStudyRepository();
      final container = ProviderContainer(
        overrides: [
          bibleStudyRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )
        ..listen(adminBibleStudyCoursesProvider, (_, _) {})
        ..listen(adminBibleStudyLessonsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(bibleStudyCourseDeleteViewModelProvider('c1').notifier)
          .delete();

      expect(
        container.read(bibleStudyCourseDeleteViewModelProvider('c1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(bibleStudyCourseDeleteViewModelProvider('c1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedCourseId, 'c1');
      expect(container.read(adminBibleStudyCoursesProvider).value, isNotNull);
      expect(container.read(adminBibleStudyLessonsProvider).value, isNotNull);
    },
  );
}
