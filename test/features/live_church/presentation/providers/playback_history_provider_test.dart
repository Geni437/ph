import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/playback_history_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_live_church_repository.dart';

void main() {
  ProviderContainer buildContainer() => ProviderContainer(
    overrides: [
      liveChurchRepositoryProvider.overrideWithValue(
        FakeLiveChurchRepository(),
      ),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
  );

  testWidgets('playbackHistory resolves with both progress rows', (
    tester,
  ) async {
    final container = buildContainer();

    final state = await settled(tester, container, playbackHistoryProvider);

    expect(state.value, hasLength(2));
  });

  testWidgets(
    'continueWatching is a derived view filtering out finished sermons — '
    'not a second fetch',
    (tester) async {
      final container = buildContainer();

      final state = await settled(tester, container, continueWatchingProvider);

      // testSermon (600/2400s) is unfinished; testPodcastSermon (300/300s)
      // is finished and should be excluded.
      expect(state.value, hasLength(1));
      expect(state.value!.single.sermon.id, testSermon.id);
    },
  );
}
