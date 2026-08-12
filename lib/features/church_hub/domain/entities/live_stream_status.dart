import 'package:freezed_annotation/freezed_annotation.dart';

part 'live_stream_status.freezed.dart';

@freezed
sealed class LiveStreamStatus with _$LiveStreamStatus {
  const factory LiveStreamStatus({
    required bool isLive,
    String? title,
    String? thumbnailUrl,
    String? youtubeVideoId,
  }) = _LiveStreamStatus;
}
