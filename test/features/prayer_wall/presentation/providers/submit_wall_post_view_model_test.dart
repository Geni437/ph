import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/submit_wall_post_view_model.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/wall_posts_provider.dart';

import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  testWidgets(
    'submit transitions AsyncLoading -> AsyncData, sends isAnonymous '
    'through, and re-fetches wallPostsProvider',
    (tester) async {
      final fakeRepository = FakePrayerWallRepository();
      final container = ProviderContainer(
        overrides: [
          prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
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
          .read(submitWallPostViewModelProvider.notifier)
          .submit(message: 'Please pray for me.', isAnonymous: true);

      expect(
        container.read(submitWallPostViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(submitWallPostViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSubmitArgs?.isAnonymous, isTrue);
      expect(fakeRepository.lastSubmitArgs?.message, 'Please pray for me.');
      expect(container.read(wallPostsProvider).value, isNotNull);
    },
  );

  testWidgets('submit transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakePrayerWallRepository(
      failureToReturn: const Failure.server(message: 'Submit failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(submitWallPostViewModelProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(submitWallPostViewModelProvider.notifier)
        .submit(message: 'test', isAnonymous: false);
    await tester.pumpAndSettle();

    final state = container.read(submitWallPostViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
