import 'dart:async';
import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'local_cache_store.g.dart';

/// A cached value plus when it was written — callers decide for
/// themselves whether [cachedAt] is still fresh enough to trust as the
/// only copy, or whether a background refresh should also run.
class CachedValue<T> {
  const CachedValue({required this.data, required this.cachedAt});

  final T data;
  final DateTime cachedAt;
}

/// Thin `shared_preferences` wrapper for the "relatively static content
/// loads instantly, then refreshes in the background" pattern — every key
/// stores `{data, cachedAt}` as one JSON string. Deliberately simple (no
/// TTL/eviction policy of its own): callers that want stale-while-
/// revalidate behavior implement that themselves using [CachedValue]'s
/// own `cachedAt`, same as every other repository in this codebase owns
/// its own caching decision rather than this store making one for them.
class LocalCacheStore {
  const LocalCacheStore();

  // A generous but bounded wait — real platform plugin calls settle in
  // milliseconds; this only ever kicks in when there's no plugin
  // implementation behind the call at all (e.g. a test that never
  // configured a mock store), where the call could otherwise hang
  // forever instead of failing. Caching is best-effort and must never
  // block the real data fetch it's meant to be an optimization on top
  // of.
  static const Duration _timeout = Duration(seconds: 2);

  Future<CachedValue<T>?> read<T>(
    String key,
    T Function(dynamic json) fromJson,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(_timeout);
      final String? raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return CachedValue(
        data: fromJson(decoded['data']),
        cachedAt: DateTime.parse(decoded['cachedAt'] as String),
      );
    } on Object {
      // A corrupt/incompatible entry (e.g. the cached shape changed
      // across an app update), or the platform plugin being unavailable
      // at all, is treated as no cache at all, not an error — the
      // caller falls through to the network exactly like a cold start
      // with nothing cached yet.
      return null;
    }
  }

  Future<void> write<T>(
    String key,
    T value,
    dynamic Function(T value) toJson,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(_timeout);
      await prefs.setString(
        key,
        jsonEncode({
          'data': toJson(value),
          'cachedAt': DateTime.now().toIso8601String(),
        }),
      );
    } on Object {
      // Caching is a best-effort optimization — a write failure (e.g.
      // disk full, or the platform plugin being unavailable) must never
      // stop the caller from returning the freshly-fetched data it
      // already has.
    }
  }
}

@riverpod
LocalCacheStore localCacheStore(Ref ref) => const LocalCacheStore();

/// The stale-while-revalidate pattern applied consistently everywhere a
/// repository wants "relatively static content loads instantly, then
/// syncs in the background": read [key] from [cache] first — if present,
/// return it immediately and kick off [fetchFresh] in the background,
/// writing its result back to [cache] and calling [onFresh] once it
/// lands (typically `ref.invalidateSelf` on the calling provider, so the
/// UI swaps to fresh data a moment later). If there's no cache yet (a
/// cold start), falls straight through to [fetchFresh] and returns that
/// directly — behaves exactly as it did before caching existed.
///
/// A background refresh failure is swallowed, not surfaced — the cached
/// copy already returned is still valid to keep showing; a genuine
/// outage will surface normally the next time nothing is cached (or the
/// next explicit pull-to-refresh, which bypasses this helper entirely by
/// calling the repository's underlying fetch directly).
///
/// [onFresh] only fires when the refreshed data actually differs from
/// what's cached (compared via their JSON encoding, since `List`
/// equality is by reference, not by contents) — critically, this is
/// what keeps a caller that reacts to [onFresh] by invalidating the
/// provider (see this function's own doc comment) from looping forever:
/// an unconditional invalidate would itself re-trigger this same
/// warm-cache background-refresh path on every rebuild, forever, even
/// once the data has stopped changing.
Future<T> staleWhileRevalidate<T>({
  required LocalCacheStore cache,
  required String key,
  required Future<T> Function() fetchFresh,
  required T Function(dynamic json) fromJson,
  required dynamic Function(T value) toJson,
  required void Function(T fresh) onFresh,
}) async {
  final CachedValue<T>? cached = await cache.read<T>(key, fromJson);
  if (cached == null) {
    final T fresh = await fetchFresh();
    await cache.write(key, fresh, toJson);
    return fresh;
  }

  unawaited(
    fetchFresh().then((fresh) async {
      if (jsonEncode(toJson(fresh)) == jsonEncode(toJson(cached.data))) {
        return;
      }
      await cache.write(key, fresh, toJson);
      onFresh(fresh);
    }).catchError((_) {}),
  );
  return cached.data;
}
