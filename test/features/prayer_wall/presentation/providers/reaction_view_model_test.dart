import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/my_reaction_provider.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/reaction_view_model.dart';

import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  testWidgets(
    'react transitions AsyncLoading -> AsyncData and updates '
    'myReactionProvider to true',
    (tester) async {
      final fakeRepository = FakePrayerWallRepository();
      final container = ProviderContainer(
        overrides: [
          prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myReactionProvider(testWallPost.id), (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(myReactionProvider(testWallPost.id)).value, isFalse);

      final future = container
          .read(reactionViewModelProvider(testWallPost.id).notifier)
          .react();

      expect(
        container.read(reactionViewModelProvider(testWallPost.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(reactionViewModelProvider(testWallPost.id)),
        const AsyncData<void>(null),
      );
      expect(container.read(myReactionProvider(testWallPost.id)).value, isTrue);
    },
  );

  testWidgets('react transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakePrayerWallRepository(
      failureToReturn: const Failure.server(message: 'React failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(reactionViewModelProvider(testWallPost.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(reactionViewModelProvider(testWallPost.id).notifier)
        .react();
    await tester.pumpAndSettle();

    final state = container.read(reactionViewModelProvider(testWallPost.id));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
