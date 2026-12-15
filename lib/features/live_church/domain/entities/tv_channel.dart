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
    this.sectionId,
    this.tvFixed = false,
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
    sectionId: json['section_id'] as String?,
    tvFixed: json['tv_fixed'] as bool? ?? false,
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

  /// The TV playlist section a TV video belongs to; null = not sorted yet.
  final String? sectionId;

  /// Plays only where it's placed on the timeline, not in the loop.
  final bool tvFixed;

  bool get isReady => status == 'ready';
  bool get isFiller => contentType == 'tv_filler';

  /// A video uploaded for the TV channel (not a members' sermon or a radio file).
  bool get isTvVideo => contentType == 'tv_filler' || contentType == 'other';

  /// Plays in the channel's loop, in list order, whenever nothing is scheduled.
  bool get inTvLoop => isTvVideo && !tvFixed;

  /// Sorts items the way the station plays them.
  static int playOrder(MediaServerItem a, MediaServerItem b) {
    final int byOrder = (a.sortOrder ?? 1 << 30).compareTo(b.sortOrder ?? 1 << 30);
    if (byOrder != 0) return byOrder;
    return (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0));
  }
}

/// A section of the TV playlist (Sermons, Testimonies, ...). Its videos play
/// in its order, after the sections before it, looping.
class TvSection {
  const TvSection({required this.id, required this.name, required this.sortOrder, this.itemCount = 0});

  factory TvSection.fromJson(Map<String, dynamic> json) => TvSection(
    id: json['id'] as String,
    name: json['name'] as String,
    sortOrder: (json['sort_order'] as num).toInt(),
    itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String name;
  final int sortOrder;
  final int itemCount;
}

/// One playlist video's airing, as the TV channel plans it.
class PlaylistBlock {
  const PlaylistBlock({
    required this.mediaItemId,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.sectionId,
    this.sectionName,
  });

  factory PlaylistBlock.fromJson(Map<String, dynamic> json) => PlaylistBlock(
    mediaItemId: json['mediaItemId'] as String,
    title: json['title'] as String,
    sectionId: json['sectionId'] as String?,
    sectionName: json['sectionName'] as String?,
    startsAt: DateTime.parse(json['startsAt'] as String).toLocal(),
    endsAt: DateTime.parse(json['endsAt'] as String).toLocal(),
  );

  /// The server's compact plan: each video once (`items`), then
  /// `[item index, start ms, end ms]` per airing (`blocks`).
  static List<PlaylistBlock> listFromCompact(Map<String, dynamic> json) {
    final List<Map<String, dynamic>> items = [
      for (final Object? i in json['items'] as List<dynamic>? ?? const []) i! as Map<String, dynamic>,
    ];
    return [
      for (final Object? b in json['blocks'] as List<dynamic>? ?? const [])
        if (b case [final num i, final num start, final num end] when i.toInt() < items.length)
          PlaylistBlock(
            mediaItemId: items[i.toInt()]['mediaItemId'] as String,
            title: items[i.toInt()]['title'] as String,
            sectionId: items[i.toInt()]['sectionId'] as String?,
            sectionName: items[i.toInt()]['sectionName'] as String?,
            startsAt: DateTime.fromMillisecondsSinceEpoch(start.toInt()),
            endsAt: DateTime.fromMillisecondsSinceEpoch(end.toInt()),
          ),
    ];
  }

  final String mediaItemId;
  final String title;
  final String? sectionId;
  final String? sectionName;
  final DateTime startsAt;
  final DateTime endsAt;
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
