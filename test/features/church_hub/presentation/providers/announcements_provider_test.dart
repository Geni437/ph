import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/cache/local_cache_store.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/announcements_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    "resolves to the repository's announcement list on success",
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(
            FakeChurchHubRepository(),
          ),
        ],
      );

      final state = await settled(tester, container, announcementsProvider);

      expect(state.value, [testAnnouncement]);
    },
  );

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(
            failureToReturn: const Failure.network(),
          ),
        ),
      ],
    );

    final state = await settled(tester, container, announcementsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<NetworkFailure>());
  });

  testWidgets(
    'returns a cached announcement list immediately, surviving a failed '
    'background refresh, on a warm start',
    (tester) async {
      await const LocalCacheStore().write<List<Map<String, dynamic>>>(
        'cache.announcements',
        [
          {
            'id': 'cached1',
            'title': 'Cached Announcement',
            'body': 'From a previous session.',
            'isPinned': false,
            'publishedAt': DateTime(2026).toIso8601String(),
            'imageUrl': null,
            'expiresAt': null,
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
          churchHubRepositoryProvider.overrideWithValue(
            FakeChurchHubRepository(
              failureToReturn: const Failure.network(),
            ),
          ),
        ],
      );

      final state = await settled(tester, container, announcementsProvider);

      expect(state.value?.single.id, 'cached1');
      expect(state.value?.single.title, 'Cached Announcement');
    },
  );
}
