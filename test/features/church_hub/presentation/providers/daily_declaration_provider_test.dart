import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/cache/local_cache_store.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/daily_declaration_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_church_hub_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('resolves to AsyncData with the repository value on success', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(),
        ),
      ],
    );

    final state = await settled(tester, container, dailyDeclarationProvider);

    expect(state.value, isNull);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(
          FakeChurchHubRepository(
            failureToReturn: const Failure.server(message: 'boom'),
          ),
        ),
      ],
    );

    final state = await settled(tester, container, dailyDeclarationProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());
  });

  testWidgets(
    'returns a cached declaration immediately, surviving a failed '
    'background refresh, on a warm start',
    (tester) async {
      await const LocalCacheStore().write<Map<String, dynamic>>(
        'cache.dailyDeclaration',
        {
          'id': 'cached1',
          'kind': 'declaration',
          'contentDate': DateTime(2026).toIso8601String(),
          'body': 'Cached from a previous session.',
          'reference': null,
        },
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
              failureToReturn: const Failure.server(message: 'boom'),
            ),
          ),
        ],
      );

      final state = await settled(tester, container, dailyDeclarationProvider);

      expect(state.value?.id, 'cached1');
      expect(state.value?.body, 'Cached from a previous session.');
    },
  );
}
