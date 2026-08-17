import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/events_repository_impl.dart';
import '../../domain/entities/event.dart';

part 'events_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<List<Event>> events(Ref ref) async {
  final repository = ref.watch(eventsRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<List<Event>>(
    cache: cache,
    key: 'cache.events',
    fetchFresh: () async {
      final result = await repository.getEvents();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) => (json as List)
        .map((row) => _eventFromJson(row as Map<String, dynamic>))
        .toList(),
    toJson: (value) => value.map(_eventToJson).toList(),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _eventToJson(Event event) => {
  'id': event.id,
  'title': event.title,
  'startsAt': event.startsAt.toIso8601String(),
  'endsAt': event.endsAt?.toIso8601String(),
  'description': event.description,
  'location': event.location,
  'imageUrl': event.imageUrl,
  'categoryId': event.categoryId,
  'categoryName': event.categoryName,
};

Event _eventFromJson(Map<String, dynamic> json) => Event(
  id: json['id'] as String,
  title: json['title'] as String,
  startsAt: DateTime.parse(json['startsAt'] as String),
  endsAt: json['endsAt'] == null ? null : DateTime.parse(json['endsAt'] as String),
  description: json['description'] as String?,
  location: json['location'] as String?,
  imageUrl: json['imageUrl'] as String?,
  categoryId: json['categoryId'] as String?,
  categoryName: json['categoryName'] as String?,
);
