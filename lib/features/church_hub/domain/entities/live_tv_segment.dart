import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_tv_segment.freezed.dart';

/// One Live TV broadcast, live or archived — see `live_tv_segments`
/// migration for why this replaced the old no-history singleton.
/// [streamUrl] takes priority over [youtubeVideoId] when both are set,
/// same convention `LiveStreamStatus` already established.
@freezed
sealed class LiveTvSegment with _$LiveTvSegment {
  const factory LiveTvSegment({
    required String id,
    required bool isLive,
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
    DateTime? startedAt,
    DateTime? endedAt,
  }) = _LiveTvSegment;
}

extension LiveTvSegmentX on LiveTvSegment {
  bool get hasPlayableSource =>
      (streamUrl != null && streamUrl!.isNotEmpty) ||
      (youtubeVideoId != null && youtubeVideoId!.isNotEmpty);
}
