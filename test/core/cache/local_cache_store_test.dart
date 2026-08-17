import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/cache/local_cache_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LocalCacheStore', () {
    test('read returns null when nothing has been written', () async {
      const store = LocalCacheStore();

      final result = await store.read<int>('missing', (json) => json as int);

      expect(result, isNull);
    });

    test('write then read round-trips the value and a cachedAt', () async {
      const store = LocalCacheStore();

      await store.write<List<String>>(
        'names',
        ['Ann', 'Ben'],
        (value) => value,
      );
      final result = await store.read<List<String>>(
        'names',
        (json) => (json as List).cast<String>(),
      );

      expect(result, isNotNull);
      expect(result!.data, ['Ann', 'Ben']);
      expect(
        result.cachedAt.difference(DateTime.now()).inSeconds.abs(),
        lessThan(5),
      );
    });

    test('read returns null for a corrupt/incompatible entry', () async {
      SharedPreferences.setMockInitialValues({'broken': 'not valid json{'});
      const store = LocalCacheStore();

      final result = await store.read<int>('broken', (json) => json as int);

      expect(result, isNull);
    });
  });

  group('staleWhileRevalidate', () {
    test('falls through to fetchFresh on a cold start (no cache yet)', () async {
      const store = LocalCacheStore();
      var freshCallCount = 0;
      var onFreshCallCount = 0;

      final result = await staleWhileRevalidate<int>(
        cache: store,
        key: 'counter',
        fetchFresh: () async {
          freshCallCount++;
          return 42;
        },
        fromJson: (json) => json as int,
        toJson: (value) => value,
        onFresh: (_) => onFreshCallCount++,
      );

      expect(result, 42);
      expect(freshCallCount, 1);
      // A cold start returns fetchFresh's result directly — onFresh is
      // only for the background-refresh path, not this one.
      expect(onFreshCallCount, 0);

      final cached = await store.read<int>('counter', (json) => json as int);
      expect(cached?.data, 42);
    });

    test(
      'returns the cached value immediately and refreshes in the background',
      () async {
        const store = LocalCacheStore();
        await store.write<int>('counter', 1, (value) => value);

        var onFreshCallCount = 0;
        int? freshValue;

        final result = await staleWhileRevalidate<int>(
          cache: store,
          key: 'counter',
          fetchFresh: () async => 2,
          fromJson: (json) => json as int,
          toJson: (value) => value,
          onFresh: (fresh) {
            onFreshCallCount++;
            freshValue = fresh;
          },
        );

        // The cached value (1) comes back immediately...
        expect(result, 1);

        // ...and the background refresh (2) lands shortly after.
        await Future<void>.delayed(Duration.zero);
        expect(onFreshCallCount, 1);
        expect(freshValue, 2);

        final cached = await store.read<int>('counter', (json) => json as int);
        expect(cached?.data, 2);
      },
    );

    test('a failed background refresh does not throw or call onFresh', () async {
      const store = LocalCacheStore();
      await store.write<int>('counter', 1, (value) => value);
      var onFreshCallCount = 0;

      final result = await staleWhileRevalidate<int>(
        cache: store,
        key: 'counter',
        fetchFresh: () async => throw Exception('network down'),
        fromJson: (json) => json as int,
        toJson: (value) => value,
        onFresh: (_) => onFreshCallCount++,
      );

      expect(result, 1);
      await Future<void>.delayed(Duration.zero);
      expect(onFreshCallCount, 0);
    });

    test(
      'does not call onFresh (or rewrite the cache) when the refreshed '
      'value is unchanged — a caller that invalidates its provider from '
      'onFresh would otherwise loop forever once the data stops changing',
      () async {
        const store = LocalCacheStore();
        await store.write<List<int>>('items', [1, 2, 3], (value) => value);
        var onFreshCallCount = 0;

        final result = await staleWhileRevalidate<List<int>>(
          cache: store,
          key: 'items',
          // A fresh List instance with the same contents — equal by
          // value, not by reference, which is exactly what a real
          // repository call returns every time.
          fetchFresh: () async => [1, 2, 3],
          fromJson: (json) => (json as List).cast<int>(),
          toJson: (value) => value,
          onFresh: (_) => onFreshCallCount++,
        );

        expect(result, [1, 2, 3]);
        await Future<void>.delayed(Duration.zero);
        expect(onFreshCallCount, 0);
      },
    );
  });
}
