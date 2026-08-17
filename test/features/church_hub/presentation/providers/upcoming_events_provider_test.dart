import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/cache/local_cache_store.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/upcoming_events_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets("resolves to the repository's upcoming events on success", (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, upcomingEventsProvider);

    expect(state.value, [testEventSummary]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(failureToReturn: const Failure.network()),
        ),
      ],
    );

    final state = await settled(tester, container, upcomingEventsProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<NetworkFailure>());
  });

  testWidgets(
    'returns cached upcoming events immediately, surviving a failed '
    'background refresh, on a warm start',
    (tester) async {
      await const LocalCacheStore().write<List<Map<String, dynamic>>>(
        'cache.upcomingEvents',
        [
          {
            'id': 'cached1',
            'title': 'Cached Event',
            'startsAt': DateTime(2026).toIso8601String(),
            'endsAt': null,
            'location': null,
            'imageUrl': null,
          },
        ],
        (value) => value,
      );

      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(
            FakeChurchHubRepository(failureToReturn: const Failure.network()),
          ),
        ],
      );

      final state = await settled(tester, container, upcomingEventsProvider);

      expect(state.value?.single.id, 'cached1');
      expect(state.value?.single.title, 'Cached Event');
    },
  );
}
