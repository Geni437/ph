import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_stream_status.freezed.dart';

/// [streamUrl] is a direct HLS (`.m3u8`) stream — e.g. a real 24/7 TV
/// network — played via `video_player`/`chewie`. [youtubeVideoId] stays
/// for a YouTube-hosted live stream instead. The client picks whichever
/// is set, preferring [streamUrl] when both are (there's only ever one
/// live view, not two).
@freezed
sealed class LiveStreamStatus with _$LiveStreamStatus {
  const factory LiveStreamStatus({
    required bool isLive,
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
    String? streamUrl,
  }) = _LiveStreamStatus;
}
