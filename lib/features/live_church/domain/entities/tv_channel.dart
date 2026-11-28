/// A file stored on the self-hosted media server (`server/api` `media_items`).
class MediaServerItem {
  const MediaServerItem({
    required this.id,
    required this.title,
    required this.contentType,
    required this.status,
    this.durationSeconds,
  });

  factory MediaServerItem.fromJson(Map<String, dynamic> json) => MediaServerItem(
        id: json['id'] as String,
        title: json['title'] as String,
        contentType: json['content_type'] as String,
        status: json['status'] as String,
        durationSeconds: json['duration_seconds'] as int?,
      );

  final String id;
  final String title;
  final String contentType;
  final String status;
  final int? durationSeconds;

  bool get isReady => status == 'ready';
  bool get isFiller => contentType == 'tv_filler';
}

/// One `tv_schedule` row: airs weekly on [dayOfWeek] (0 = Sunday) or once on
/// [airDate], at [startTime] in the channel's time zone.
class TvScheduleEntry {
  const TvScheduleEntry({
    required this.id,
    required this.mediaItemId,
    required this.title,
    required this.startTime,
    this.dayOfWeek,
    this.airDate,
    this.durationSeconds,
  });

  factory TvScheduleEntry.fromJson(Map<String, dynamic> json) => TvScheduleEntry(
        id: json['id'] as String,
        mediaItemId: json['media_item_id'] as String,
        title: json['title'] as String,
        startTime: json['start_time'] as String,
        dayOfWeek: json['day_of_week'] as int?,
        airDate: json['air_date'] as String?,
        durationSeconds: json['duration_seconds'] as int?,
      );

  final String id;
  final String mediaItemId;
  final String title;
  final String startTime;
  final int? dayOfWeek;
  final String? airDate;
  final int? durationSeconds;
}
