/// One entry of the radio's weekly programme (`GET /api/radio/schedule`).
/// Repeats weekly ([dayOfWeek], 0 = Sunday) or airs once ([airDate]).
class RadioScheduleEntry {
  const RadioScheduleEntry({
    required this.id,
    required this.title,
    required this.isLive,
    required this.startTime,
    this.description,
    this.mediaItemId,
    this.mediaTitle,
    this.dayOfWeek,
    this.airDate,
    this.durationMinutes,
    this.durationSeconds,
  });

  factory RadioScheduleEntry.fromJson(Map<String, dynamic> json) => RadioScheduleEntry(
    id: json['id'] as String,
    title: (json['title'] as String?) ?? '',
    description: json['description'] as String?,
    isLive: (json['is_live'] as bool?) ?? false,
    mediaItemId: json['media_item_id'] as String?,
    mediaTitle: json['media_title'] as String?,
    dayOfWeek: (json['day_of_week'] as num?)?.toInt(),
    airDate: json['air_date'] == null ? null : DateTime.parse(json['air_date'] as String),
    startTime: (json['start_time'] as String?) ?? '00:00:00',
    durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
    durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  );

  final String id;
  final String title;
  final String? description;

  /// A live slot (a presenter or the service); otherwise a recording.
  final bool isLive;
  final String? mediaItemId;

  /// The recording's own title, for recorded entries.
  final String? mediaTitle;
  final int? dayOfWeek;
  final DateTime? airDate;

  /// `HH:MM:SS`, the station's local time.
  final String startTime;

  /// A live slot's planned length.
  final int? durationMinutes;

  /// A recording's length, once the station has measured it.
  final int? durationSeconds;

  int get startMinutes {
    final List<String> parts = startTime.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  /// How long it runs, when known.
  Duration? get length => isLive
      ? (durationMinutes == null ? null : Duration(minutes: durationMinutes!))
      : (durationSeconds == null ? null : Duration(seconds: durationSeconds!));

  /// Whether it airs on [day] (a date, no time).
  bool airsOn(DateTime day) =>
      airDate != null ? _sameDay(airDate!, day) : dayOfWeek == day.weekday % 7;
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// What kind of thing is on air now (`GET /api/radio/now`).
enum RadioOnAirKind {
  /// A presenter's microphone, live from the admin app.
  live,

  /// The church service's sound, carried from the Studio.
  studio,
  scheduled,
  rotation,
  off;

  static RadioOnAirKind parse(String? value) =>
      RadioOnAirKind.values.firstWhere((k) => k.name == value, orElse: () => RadioOnAirKind.off);

  bool get isLive => this == live || this == studio;
}

class RadioNow {
  const RadioNow({
    required this.kind,
    required this.title,
    required this.followStudio,
    this.startedAt,
    this.listenUrl,
    this.scheduleId,
    this.nextTitle,
  });

  factory RadioNow.fromJson(Map<String, dynamic> json) => RadioNow(
    kind: RadioOnAirKind.parse(json['kind'] as String?),
    title: (json['title'] as String?) ?? '',
    followStudio: (json['followStudio'] as bool?) ?? false,
    startedAt: json['startedAt'] == null ? null : DateTime.parse(json['startedAt'] as String).toLocal(),
    listenUrl: json['listenUrl'] as String?,
    scheduleId: json['scheduleId'] as String?,
    nextTitle: json['nextTitle'] as String?,
  );

  final RadioOnAirKind kind;
  final String title;

  /// Whether the radio carries the Studio's sound while the Studio is live.
  final bool followStudio;
  final DateTime? startedAt;

  /// The station's HLS address; null when the server has no public live host.
  final String? listenUrl;

  /// The programme entry this falls in, if any.
  final String? scheduleId;

  /// What the station plays after the current item.
  final String? nextTitle;
}

/// A track queued with "play next" in the radio studio.
class RadioQueueEntry {
  const RadioQueueEntry({required this.id, required this.mediaItemId, required this.title, this.durationSeconds});

  factory RadioQueueEntry.fromJson(Map<String, dynamic> json) => RadioQueueEntry(
    id: json['id'] as String,
    mediaItemId: json['media_item_id'] as String,
    title: (json['title'] as String?) ?? '',
    durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
  );

  final String id;
  final String mediaItemId;
  final String title;
  final int? durationSeconds;
}
