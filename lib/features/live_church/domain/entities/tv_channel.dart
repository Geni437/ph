/// A file stored on the self-hosted media server (`server/api` `media_items`).
class MediaServerItem {
  const MediaServerItem({
    required this.id,
    required this.title,
    required this.contentType,
    required this.status,
    this.durationSeconds,
    this.description,
    this.sortOrder,
    this.filePath,
    this.fileSizeBytes,
    this.createdAt,
    this.speechCleanup = false,
  });

  factory MediaServerItem.fromJson(Map<String, dynamic> json) => MediaServerItem(
    id: json['id'] as String,
    title: json['title'] as String,
    contentType: json['content_type'] as String,
    status: json['status'] as String,
    durationSeconds: json['duration_seconds'] as int?,
    description: json['description'] as String?,
    sortOrder: (json['sort_order'] as num?)?.toInt(),
    filePath: json['file_path'] as String?,
    fileSizeBytes: int.tryParse('${json['file_size_bytes'] ?? ''}'),
    createdAt: json['created_at'] == null ? null : DateTime.tryParse(json['created_at'] as String),
    speechCleanup: json['speech_cleanup'] as bool? ?? false,
  );

  final String id;
  final String title;
  final String contentType;
  final String status;
  final int? durationSeconds;
  final String? description;

  /// Play/list order within its type (rotation, filler, cartwall); null = after
  /// the ordered ones, oldest first.
  final int? sortOrder;
  final String? filePath;
  final int? fileSizeBytes;
  final DateTime? createdAt;

  /// The radio removes background noise and evens out the voice when it plays
  /// this item. On by default for sermons and messages; never meant for music.
  final bool speechCleanup;

  bool get isReady => status == 'ready';
  bool get isFiller => contentType == 'tv_filler';

  /// Sorts items the way the station plays them.
  static int playOrder(MediaServerItem a, MediaServerItem b) {
    final int byOrder = (a.sortOrder ?? 1 << 30).compareTo(b.sortOrder ?? 1 << 30);
    if (byOrder != 0) return byOrder;
    return (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0));
  }
}

/// Where a media item is used, shown before deleting it.
class MediaUsage {
  const MediaUsage({required this.tvSchedule, required this.radioSchedule, required this.radioQueue});

  factory MediaUsage.fromJson(Map<String, dynamic> json) => MediaUsage(
    tvSchedule: (json['tvSchedule'] as num?)?.toInt() ?? 0,
    radioSchedule: (json['radioSchedule'] as num?)?.toInt() ?? 0,
    radioQueue: (json['radioQueue'] as num?)?.toInt() ?? 0,
  );

  final int tvSchedule;
  final int radioSchedule;
  final int radioQueue;

  bool get isUsed => tvSchedule + radioSchedule + radioQueue > 0;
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
