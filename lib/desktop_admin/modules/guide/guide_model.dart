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

const int secondsPerDay = 24 * 60 * 60;

/// A length the guide uses when a file hasn't been measured yet.
const int unknownLengthSeconds = 30 * 60;

/// One programme as drawn on a day's timeline. Times are in seconds, so a
/// 3:43 song is placed and followed exactly, with no rounding gaps.
class GuideBlock {
  const GuideBlock({
    required this.id,
    required this.channel,
    required this.title,
    required this.startSecond,
    required this.lengthSeconds,
    required this.lengthKnown,
    required this.weekly,
    this.mediaItemId,
    this.detail,
    this.isLive = false,
    this.cutAtSecond,
    this.dayOfWeek,
    this.airDate,
    this.playlist = false,
    this.sectionName,
  });

  final String id;
  final GuideChannel channel;
  final String title;
  final String? mediaItemId;

  /// The recording's own name when it differs from [title].
  final String? detail;

  /// Seconds after midnight of the day shown; negative when it began the
  /// evening before and runs past midnight.
  final int startSecond;
  final int lengthSeconds;

  /// False until the server has measured the file.
  final bool lengthKnown;

  /// A radio live slot (a presenter or the service), resizable.
  final bool isLive;
  final bool weekly;

  /// Where the next programme's start cuts this one off, if before its end.
  final int? cutAtSecond;
  final int? dayOfWeek;
  final String? airDate;

  /// Placed by the TV playlist in free time, not by a clock-time slot: it
  /// can't be moved or taken off on the timeline, and never blocks a drop.
  final bool playlist;

  /// The playlist section it belongs to.
  final String? sectionName;

  int get endSecond => startSecond + lengthSeconds;

  /// Where it actually stops airing.
  int get airedEndSecond => cutAtSecond ?? endSecond;

  bool isOnAirAt(int second) => second >= startSecond && second < airedEndSecond;

  GuideBlock copyWith({int? startSecond, int? lengthSeconds, int? cutAtSecond}) => GuideBlock(
    id: id,
    channel: channel,
    title: title,
    mediaItemId: mediaItemId,
    detail: detail,
    startSecond: startSecond ?? this.startSecond,
    lengthSeconds: lengthSeconds ?? this.lengthSeconds,
    lengthKnown: lengthKnown,
    isLive: isLive,
    weekly: weekly,
    cutAtSecond: cutAtSecond ?? this.cutAtSecond,
    dayOfWeek: dayOfWeek,
    airDate: airDate,
    playlist: playlist,
    sectionName: sectionName,
  );
}

String ymd(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int _secondsOf(String hhmmss) {
  final List<String> p = hhmmss.split(':');
  return int.parse(p[0]) * 3600 + int.parse(p[1]) * 60 + (p.length > 2 ? int.parse(p[2].split('.').first) : 0);
}

bool _airsOn(DateTime day, int? dayOfWeek, String? airDate) =>
    airDate != null ? airDate == ymd(day) : dayOfWeek == day.weekday % 7;

GuideBlock _tvBlock(TvScheduleEntry e, int shift) => GuideBlock(
  id: e.id,
  channel: GuideChannel.tv,
  title: e.title,
  mediaItemId: e.mediaItemId,
  startSecond: _secondsOf(e.startTime) + shift,
  lengthSeconds: (e.durationSeconds ?? unknownLengthSeconds).clamp(1, secondsPerDay),
  lengthKnown: e.durationSeconds != null,
  weekly: e.airDate == null,
  dayOfWeek: e.dayOfWeek,
  airDate: e.airDate,
);

GuideBlock _radioBlock(RadioScheduleEntry e, int shift) {
  final Duration? length = e.length;
  return GuideBlock(
    id: e.id,
    channel: GuideChannel.radio,
    title: e.title,
    mediaItemId: e.mediaItemId,
    detail: !e.isLive && e.mediaTitle != null && e.mediaTitle != e.title ? e.mediaTitle : null,
    startSecond: _secondsOf(e.startTime) + shift,
    lengthSeconds: (length?.inSeconds ?? unknownLengthSeconds).clamp(1, secondsPerDay),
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
        final GuideBlock b = _tvBlock(e, -secondsPerDay);
        if (b.endSecond > 0) blocks.add(b);
      }
    }
  } else {
    for (final RadioScheduleEntry e in radio) {
      final String? date = e.airDate == null ? null : ymd(e.airDate!);
      if (_airsOn(day, e.dayOfWeek, date)) blocks.add(_radioBlock(e, 0));
      if (_airsOn(previous, e.dayOfWeek, date)) {
        final GuideBlock b = _radioBlock(e, -secondsPerDay);
        if (b.endSecond > 0) blocks.add(b);
      }
    }
  }
  blocks.sort((a, b) => a.startSecond.compareTo(b.startSecond));
  // On the radio a live slot only labels the time; it doesn't stop a
  // recording. Everything else is cut by the next programme's start.
  for (int i = 0; i < blocks.length - 1; i++) {
    final GuideBlock next = blocks[i + 1];
    if (next.startSecond < blocks[i].endSecond && !(channel == GuideChannel.radio && next.isLive)) {
      blocks[i] = blocks[i].copyWith(cutAtSecond: next.startSecond);
    }
  }
  return blocks;
}

/// The TV playlist's airings on [day], as blocks at their exact times
/// (seconds from the day's midnight; negative when one began the evening before).
List<GuideBlock> playlistBlocksForDay(DateTime day, List<PlaylistBlock> plan) {
  final DateTime midnight = DateTime(day.year, day.month, day.day);
  return [
    for (final PlaylistBlock p in plan)
      GuideBlock(
        id: 'pl:${p.mediaItemId}:${p.startsAt.difference(midnight).inSeconds}',
        channel: GuideChannel.tv,
        title: p.title,
        mediaItemId: p.mediaItemId,
        startSecond: p.startsAt.difference(midnight).inSeconds,
        lengthSeconds: p.endsAt.difference(p.startsAt).inSeconds.clamp(1, secondsPerDay),
        lengthKnown: true,
        weekly: false,
        playlist: true,
        sectionName: p.sectionName,
      ),
  ];
}

/// Where a drop at [rawSecond] lands, never overlapping anything:
///  1. within [magnetSeconds] of a neighbour's edge it joins that edge
///     (straight after it, or ending where it starts);
///  2. otherwise on a whole minute;
///  3. if that spot is taken, it goes straight after whatever is there, and
///     after the next one too if it still doesn't fit, so dropping files one
///     after another lines them up end to end.
/// [ignoreId] is the block being moved; playlist blocks give way, so they're
/// ignored too. Null when nothing fits before midnight.
int? placeStart(
  int rawSecond,
  int lengthSeconds,
  List<GuideBlock> blocks, {
  String? ignoreId,
  int magnetSeconds = 300,
}) {
  final List<GuideBlock> others = blocks.where((b) => b.id != ignoreId && !b.playlist).toList()
    ..sort((a, b) => a.startSecond.compareTo(b.startSecond));
  int start = (rawSecond / 60).round() * 60;
  int best = magnetSeconds + 1;
  for (final GuideBlock b in others) {
    for (final int candidate in [b.endSecond, b.startSecond - lengthSeconds]) {
      final int distance = (candidate - rawSecond).abs();
      if (distance <= magnetSeconds && distance < best) {
        start = candidate;
        best = distance;
      }
    }
  }
  start = start.clamp(0, secondsPerDay - 1);
  // Push past anything it would overlap.
  for (int guard = 0; guard < others.length + 1; guard++) {
    final GuideBlock? clash = others
        .where((b) => start < b.endSecond && start + lengthSeconds > b.startSecond)
        .fold<GuideBlock?>(null, (a, b) => a == null || b.endSecond > a.endSecond ? b : a);
    if (clash == null) break;
    start = clash.endSecond;
  }
  return start >= secondsPerDay ? null : start;
}

/// `HH:MM` for a second of the day.
String hhmm(int second) {
  final int s = ((second % secondsPerDay) + secondsPerDay) % secondsPerDay;
  return '${(s ~/ 3600).toString().padLeft(2, '0')}:${((s % 3600) ~/ 60).toString().padLeft(2, '0')}';
}

/// `HH:MM:SS`, what the schedule stores.
String hhmmss(int second) {
  final int s = ((second % secondsPerDay) + secondsPerDay) % secondsPerDay;
  return '${hhmm(s)}:${(s % 60).toString().padLeft(2, '0')}';
}

/// A clock time with seconds only when they aren't zero: "19:55", "19:58:43".
String clockTime(int second) => second % 60 == 0 ? hhmm(second) : hhmmss(second);

/// A file's length the way players show it: "3:43", "42:00", "1:05:00".
String duration(int seconds) {
  final int h = seconds ~/ 3600;
  final int m = (seconds % 3600) ~/ 60;
  final String ss = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}
