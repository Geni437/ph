import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/event_summary.dart';

part 'upcoming_events_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<List<EventSummary>> upcomingEvents(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<List<EventSummary>>(
    cache: cache,
    key: 'cache.upcomingEvents',
    fetchFresh: () async {
      final result = await repository.getUpcomingEvents();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) => (json as List)
        .map((row) => _eventSummaryFromJson(row as Map<String, dynamic>))
        .toList(),
    toJson: (value) => value.map(_eventSummaryToJson).toList(),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _eventSummaryToJson(EventSummary event) => {
  'id': event.id,
  'title': event.title,
  'startsAt': event.startsAt.toIso8601String(),
  'endsAt': event.endsAt?.toIso8601String(),
  'location': event.location,
  'imageUrl': event.imageUrl,
};

EventSummary _eventSummaryFromJson(Map<String, dynamic> json) => EventSummary(
  id: json['id'] as String,
  title: json['title'] as String,
  startsAt: DateTime.parse(json['startsAt'] as String),
  endsAt: json['endsAt'] == null
      ? null
      : DateTime.parse(json['endsAt'] as String),
  location: json['location'] as String?,
  imageUrl: json['imageUrl'] as String?,
);
