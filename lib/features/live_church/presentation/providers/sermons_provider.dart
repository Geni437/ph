import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/local_cache_store.dart';
import '../../../../core/error/result.dart';
import '../../data/repositories/live_church_repository_impl.dart';
import '../../domain/entities/sermon.dart';

part 'sermons_provider.g.dart';

/// Relatively static content — loads instantly from cache, then syncs
/// with Supabase in the background (see `staleWhileRevalidate`).
@riverpod
Future<List<Sermon>> sermons(Ref ref) async {
  final repository = ref.watch(liveChurchRepositoryProvider);
  final cache = ref.watch(localCacheStoreProvider);
  return staleWhileRevalidate<List<Sermon>>(
    cache: cache,
    key: 'cache.sermons',
    fetchFresh: () async {
      final result = await repository.getSermons();
      return result.fold((failure) => throw failure, (data) => data);
    },
    fromJson: (json) => (json as List)
        .map((row) => _sermonFromJson(row as Map<String, dynamic>))
        .toList(),
    toJson: (value) => value.map(_sermonToJson).toList(),
    onFresh: (_) => ref.invalidateSelf(),
  );
}

Map<String, dynamic> _sermonToJson(Sermon sermon) => {
  'id': sermon.id,
  'title': sermon.title,
  'publishedAt': sermon.publishedAt.toIso8601String(),
  'description': sermon.description,
  'speaker': sermon.speaker,
  'series': sermon.series,
  'categoryId': sermon.categoryId,
  'categoryName': sermon.categoryName,
  'thumbnailUrl': sermon.thumbnailUrl,
  'videoUrl': sermon.videoUrl,
  'audioUrl': sermon.audioUrl,
  'durationSeconds': sermon.durationSeconds,
  'isFeatured': sermon.isFeatured,
  'viewCount': sermon.viewCount,
  'isLiveRecording': sermon.isLiveRecording,
};

Sermon _sermonFromJson(Map<String, dynamic> json) => Sermon(
  id: json['id'] as String,
  title: json['title'] as String,
  publishedAt: DateTime.parse(json['publishedAt'] as String),
  description: json['description'] as String?,
  speaker: json['speaker'] as String?,
  series: json['series'] as String?,
  categoryId: json['categoryId'] as String?,
  categoryName: json['categoryName'] as String?,
  thumbnailUrl: json['thumbnailUrl'] as String?,
  videoUrl: json['videoUrl'] as String?,
  audioUrl: json['audioUrl'] as String?,
  durationSeconds: json['durationSeconds'] as int?,
  isFeatured: json['isFeatured'] as bool? ?? false,
  viewCount: json['viewCount'] as int? ?? 0,
  isLiveRecording: json['isLiveRecording'] as bool? ?? false,
);
