import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_wall/presentation/providers/wall_posts_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_prayer_wall_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository posts', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(
          FakePrayerWallRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, wallPostsProvider);

    expect(state.value, [testWallPost, testAnonymousWallPost]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        prayerWallRepositoryProvider.overrideWithValue(
          FakePrayerWallRepository(failureToReturn: const Failure.unexpected()),
        ),
      ],
    );

    final state = await settled(tester, container, wallPostsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
