import 'package:freezed_annotation/freezed_annotation.dart';

part 'sermon.freezed.dart';

@freezed
sealed class Sermon with _$Sermon {
  const factory Sermon({
    required String id,
    required String title,
    required DateTime publishedAt,
    String? description,
    String? speaker,
    String? series,
    String? categoryId,
    String? categoryName,
    String? thumbnailUrl,
    /// YouTube video ID — on-demand watching.
    String? videoUrl,
    /// Direct-playable audio file URL — "podcast" mode + downloads.
    String? audioUrl,
    int? durationSeconds,
    @Default(false) bool isFeatured,
  }) = _Sermon;
}

extension SermonX on Sermon {
  bool get hasAudio => audioUrl != null && audioUrl!.isNotEmpty;

  bool get hasVideo => videoUrl != null && videoUrl!.isNotEmpty;
}
