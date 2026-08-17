import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/cache/local_cache_store.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermons_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_live_church_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets("resolves to the repository's sermon list on success", (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, sermonsProvider);

    expect(state.value, [testSermon, testPodcastSermon, testVideoOnlySermon]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(
            failureToReturn: const Failure.network(),
          ),
        ),
      ],
    );

    final state = await settled(tester, container, sermonsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<NetworkFailure>());
  });

  testWidgets(
    'returns a cached sermon list immediately, surviving a failed '
    'background refresh, on a warm start',
    (tester) async {
      await const LocalCacheStore().write<List<Map<String, dynamic>>>(
        'cache.sermons',
        [
          {
            'id': 'cached1',
            'title': 'Cached Sermon',
            'publishedAt': DateTime(2026).toIso8601String(),
            'description': null,
            'speaker': null,
            'series': null,
            'categoryId': null,
            'categoryName': null,
            'thumbnailUrl': null,
            'videoUrl': null,
            'audioUrl': null,
            'durationSeconds': null,
            'isFeatured': false,
          },
        ],
        (value) => value,
      );

      // A repository failure in the background refresh is swallowed by
      // `staleWhileRevalidate`, so the cached value is what's still
      // showing once `pumpAndSettle` fully drains — unlike a *successful*
      // refresh, which would race the cached render and settle on the
      // fresh value instead, since these fakes resolve near-instantly.
      final container = ProviderContainer(
        overrides: [
          liveChurchRepositoryProvider.overrideWithValue(
            FakeLiveChurchRepository(
              failureToReturn: const Failure.network(),
            ),
          ),
        ],
      );

      final state = await settled(tester, container, sermonsProvider);

      expect(state.value?.single.id, 'cached1');
      expect(state.value?.single.title, 'Cached Sermon');
    },
  );
}
