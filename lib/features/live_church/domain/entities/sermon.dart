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
    /// Direct-playable HLS URL from the self-hosted media server — takes
    /// priority over [videoUrl] when both are set, same as
    /// `live_tv_segments.stream_url` takes priority over its
    /// `youtube_video_id`.
    String? hostedVideoUrl,
    /// Direct-playable audio file URL — "podcast" mode + downloads.
    String? audioUrl,
    int? durationSeconds,
    @Default(false) bool isFeatured,
    @Default(0) int viewCount,
    @Default(false) bool isLiveRecording,
  }) = _Sermon;
}

extension SermonX on Sermon {
  bool get hasAudio => audioUrl != null && audioUrl!.isNotEmpty;

  bool get hasHostedVideo =>
      hostedVideoUrl != null && hostedVideoUrl!.isNotEmpty;

  bool get hasYoutubeVideo => videoUrl != null && videoUrl!.isNotEmpty;

  bool get hasVideo => hasHostedVideo || hasYoutubeVideo;
}
