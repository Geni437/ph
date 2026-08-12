import 'package:freezed_annotation/freezed_annotation.dart';

part 'featured_sermon.freezed.dart';

@freezed
sealed class FeaturedSermon with _$FeaturedSermon {
  const factory FeaturedSermon({
    required String id,
    required String title,
    required DateTime publishedAt,
    String? speaker,
    String? series,
    String? thumbnailUrl,
  }) = _FeaturedSermon;
}
