import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/prayer_focus.dart';

part 'prayer_focus_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<PrayerFocus?> prayerFocus(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<PrayerFocus?>(
    cache: cache,
    key: 'cache.prayerFocus',
    fetchFresh: () async {
      final result = await repository.getPrayerFocus();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) =>
        json == null ? null : _prayerFocusFromJson(json as Map<String, dynamic>),
    toJson: (value) => value == null ? null : _prayerFocusToJson(value),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _prayerFocusToJson(PrayerFocus focus) => {
  'id': focus.id,
  'weekStart': focus.weekStart.toIso8601String(),
  'title': focus.title,
  'body': focus.body,
};

PrayerFocus _prayerFocusFromJson(Map<String, dynamic> json) => PrayerFocus(
  id: json['id'] as String,
  weekStart: DateTime.parse(json['weekStart'] as String),
  title: json['title'] as String,
  body: json['body'] as String,
);
