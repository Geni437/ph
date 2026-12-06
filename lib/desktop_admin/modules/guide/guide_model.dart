import '../../../features/live_church/domain/entities/radio.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';

/// The two channels the guide schedules, top to bottom.
enum GuideChannel {
  tv('Awaken TV', '01'),
  radio('Awaken Radio', '02')
  ;

  const GuideChannel(this.label, this.number);

  final String label;
  final String number;
}

const int minutesPerDay = 24 * 60;

/// A length the guide draws when a file hasn't been measured yet.
const int unknownLengthMinutes = 30;

/// One programme as drawn on a day's timeline.
class GuideBlock {
  const GuideBlock({
    required this.id,
    required this.channel,
    required this.title,
    required this.startMinute,
    required this.lengthMinutes,
    required this.lengthKnown,
    required this.weekly,
    this.detail,
    this.isLive = false,
    this.cutAtMinute,
    this.dayOfWeek,
    this.airDate,
  });

  final String id;
  final GuideChannel channel;
  final String title;

  /// The recording's own name when it differs from [title], or "Live".
  final String? detail;

  /// Minutes after midnight of the day shown; negative when it began the
  /// evening before and runs past midnight.
  final int startMinute;
  final int lengthMinutes;

  /// False until the server has measured the file; drawn at [unknownLengthMinutes].
  final bool lengthKnown;

  /// A radio live slot (a presenter or the service), resizable.
  final bool isLive;
  final bool weekly;

  /// Where the next programme's start cuts this one off, if before its end.
  final int? cutAtMinute;
  final int? dayOfWeek;
  final String? airDate;

  int get endMinute => startMinute + lengthMinutes;

  /// Where it actually stops airing.
  int get airedEndMinute => cutAtMinute ?? endMinute;

  bool isOnAirAt(int minute) => minute >= startMinute && minute < airedEndMinute;

  GuideBlock copyWith({int? startMinute, int? lengthMinutes, int? cutAtMinute, bool clearCut = false}) => GuideBlock(
    id: id,
    channel: channel,
    title: title,
    detail: detail,
    startMinute: startMinute ?? this.startMinute,
    lengthMinutes: lengthMinutes ?? this.lengthMinutes,
    lengthKnown: lengthKnown,
    isLive: isLive,
    weekly: weekly,
    cutAtMinute: clearCut ? null : (cutAtMinute ?? this.cutAtMinute),
    dayOfWeek: dayOfWeek,
    airDate: airDate,
  );
}

String ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int _minutesOf(String hhmmss) {
  final List<String> parts = hhmmss.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

bool _airsOn(DateTime day, int? dayOfWeek, String? airDate) =>
    airDate != null ? airDate == ymd(day) : dayOfWeek == day.weekday % 7;

GuideBlock _tvBlock(TvScheduleEntry e, int dayShift) {
  final int? seconds = e.durationSeconds;
  return GuideBlock(
    id: e.id,
    channel: GuideChannel.tv,
    title: e.title,
    startMinute: _minutesOf(e.startTime) + dayShift,
    lengthMinutes: seconds == null ? unknownLengthMinutes : (seconds / 60).ceil().clamp(1, minutesPerDay),
    lengthKnown: seconds != null,
    weekly: e.airDate == null,
    dayOfWeek: e.dayOfWeek,
    airDate: e.airDate,
  );
}

GuideBlock _radioBlock(RadioScheduleEntry e, int dayShift) {
  final Duration? length = e.length;
  return GuideBlock(
    id: e.id,
    channel: GuideChannel.radio,
    title: e.title,
    detail: e.isLive ? 'Live' : (e.mediaTitle != null && e.mediaTitle != e.title ? e.mediaTitle : null),
    startMinute: e.startMinutes + dayShift,
    lengthMinutes: length == null ? unknownLengthMinutes : length.inMinutes.clamp(1, minutesPerDay),
    lengthKnown: length != null,
    isLive: e.isLive,
    weekly: e.airDate == null,
    dayOfWeek: e.dayOfWeek,
    airDate: e.airDate == null ? null : ymd(e.airDate!),
  );
}

/// Everything airing on [day] for one channel, in start order: that day's
/// programmes, plus the evening before's that run past midnight (with a
/// negative start). A programme whose successor starts before it ends is cut
/// there, the way the stations play them.
List<GuideBlock> blocksForDay(
  DateTime day,
  GuideChannel channel, {
  List<TvScheduleEntry> tv = const [],
  List<RadioScheduleEntry> radio = const [],
}) {
  final DateTime previous = day.subtract(const Duration(days: 1));
  final List<GuideBlock> blocks = [];
  if (channel == GuideChannel.tv) {
    for (final TvScheduleEntry e in tv) {
      if (_airsOn(day, e.dayOfWeek, e.airDate)) blocks.add(_tvBlock(e, 0));
      if (_airsOn(previous, e.dayOfWeek, e.airDate)) {
        final GuideBlock b = _tvBlock(e, -minutesPerDay);
        if (b.endMinute > 0) blocks.add(b);
      }
    }
  } else {
    for (final RadioScheduleEntry e in radio) {
      final String? date = e.airDate == null ? null : ymd(e.airDate!);
      if (_airsOn(day, e.dayOfWeek, date)) blocks.add(_radioBlock(e, 0));
      if (_airsOn(previous, e.dayOfWeek, date)) {
        final GuideBlock b = _radioBlock(e, -minutesPerDay);
        if (b.endMinute > 0) blocks.add(b);
      }
    }
  }
  blocks.sort((a, b) => a.startMinute.compareTo(b.startMinute));
  // On the radio a live slot only labels the time; it doesn't stop a
  // recording. Everything else is cut by the next programme's start.
  for (int i = 0; i < blocks.length - 1; i++) {
    final GuideBlock next = blocks[i + 1];
    if (next.startMinute < blocks[i].endMinute && !(channel == GuideChannel.radio && next.isLive)) {
      blocks[i] = blocks[i].copyWith(cutAtMinute: next.startMinute);
    }
  }
  return blocks;
}

/// Where a drop at [rawMinute] lands: on a 5-minute grid, or straight after
/// (or before) a neighbour when within [magnet] minutes of its edge, so
/// programmes follow each other without gaps or overlaps. [ignoreId] is the
/// block being moved.
int snapStart(
  int rawMinute,
  int lengthMinutes,
  List<GuideBlock> blocks, {
  String? ignoreId,
  int grid = 5,
  int magnet = 10,
}) {
  int best = (rawMinute / grid).round() * grid;
  int bestDistance = magnet + 1;
  for (final GuideBlock b in blocks) {
    if (b.id == ignoreId) continue;
    for (final int candidate in [b.airedEndMinute, b.startMinute - lengthMinutes]) {
      final int distance = (candidate - rawMinute).abs();
      if (distance <= magnet && distance < bestDistance) {
        best = candidate;
        bestDistance = distance;
      }
    }
  }
  return best.clamp(0, minutesPerDay - grid);
}

/// `HH:MM` for a minute of the day.
String hhmm(int minute) {
  final int m = ((minute % minutesPerDay) + minutesPerDay) % minutesPerDay;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// A length in words: "45 min", "1 h 30 min".
String lengthWords(int minutes) {
  if (minutes < 60) return '$minutes min';
  final int h = minutes ~/ 60;
  final int m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}
