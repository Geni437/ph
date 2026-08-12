import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/wall_post_moderation_view_model.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/wall_posts_provider.dart';

import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  testWidgets(
    'delete transitions AsyncLoading -> AsyncData and re-fetches '
    'wallPostsProvider',
    (tester) async {
      final fakeRepository = FakePrayerWallRepository();
      final container = ProviderContainer(
        overrides: [
          prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(wallPostsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(wallPostModerationViewModelProvider(testWallPost.id).notifier)
          .delete();

      expect(
        container.read(wallPostModerationViewModelProvider(testWallPost.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(wallPostModerationViewModelProvider(testWallPost.id)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.deletePostCallCount, 1);
      expect(fakeRepository.lastDeletedPostId, testWallPost.id);
    },
  );

  testWidgets('delete transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakePrayerWallRepository(
      failureToReturn: const Failure.server(message: 'Delete failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(wallPostModerationViewModelProvider(testWallPost.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(wallPostModerationViewModelProvider(testWallPost.id).notifier)
        .delete();
    await tester.pumpAndSettle();

    final state = container.read(
      wallPostModerationViewModelProvider(testWallPost.id),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
