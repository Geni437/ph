import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/church_hub_repository_impl.dart';
import '../../domain/entities/announcement.dart';

part 'announcements_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<List<Announcement>> announcements(Ref ref) async {
  final repository = ref.watch(churchHubRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<List<Announcement>>(
    cache: cache,
    key: 'cache.announcements',
    fetchFresh: () async {
      final result = await repository.getAnnouncements();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) => (json as List)
        .map((row) => _announcementFromJson(row as Map<String, dynamic>))
        .toList(),
    toJson: (value) => value.map(_announcementToJson).toList(),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _announcementToJson(Announcement announcement) => {
  'id': announcement.id,
  'title': announcement.title,
  'body': announcement.body,
  'isPinned': announcement.isPinned,
  'publishedAt': announcement.publishedAt.toIso8601String(),
  'imageUrl': announcement.imageUrl,
  'expiresAt': announcement.expiresAt?.toIso8601String(),
};

Announcement _announcementFromJson(Map<String, dynamic> json) => Announcement(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  isPinned: json['isPinned'] as bool,
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  imageUrl: json['imageUrl'] as String?,
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
);
