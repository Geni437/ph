import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/guide/guide_model.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/tv_channel.dart';

TvScheduleEntry tv(String id, String start, {int? day, String? date, int? seconds}) => TvScheduleEntry(
  id: id,
  mediaItemId: 'm$id',
  title: 'Programme $id',
  startTime: start,
  dayOfWeek: day,
  airDate: date,
  durationSeconds: seconds,
);

int at(int h, int m, [int s = 0]) => h * 3600 + m * 60 + s;

void main() {
  // Tuesday 8 December 2026 (weekday 2 in the schedule's Sunday = 0 numbering).
  final DateTime tuesday = DateTime(2026, 12, 8);

  test('a day shows its weekly and one-off programmes in order, at their exact lengths', () {
    final blocks = blocksForDay(
      tuesday,
      GuideChannel.tv,
      tv: [
        tv('b', '19:55:00', day: 2, seconds: 223),
        tv('a', '08:00:00', date: '2026-12-08', seconds: 600),
        tv('x', '09:00:00', day: 3, seconds: 600), // Wednesday: not shown
      ],
    );
    expect(blocks.map((b) => b.id), ['a', 'b']);
    expect(blocks.last.startSecond, at(19, 55));
    expect(blocks.last.lengthSeconds, 223);
    expect(clockTime(blocks.last.endSecond), '19:58:43');
    expect(blocks.first.weekly, isFalse);
  });

  test('seconds in a stored start time are kept', () {
    final b = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('a', '19:58:43', day: 2, seconds: 200)]).single;
    expect(b.startSecond, at(19, 58, 43));
  });

  test('an unmeasured file is drawn at 30 minutes and says so', () {
    final b = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('a', '10:00:00', day: 2)]).single;
    expect(b.lengthSeconds, unknownLengthSeconds);
    expect(b.lengthKnown, isFalse);
  });

  test('the next programme cuts the one before it off', () {
    final blocks = blocksForDay(
      tuesday,
      GuideChannel.tv,
      tv: [tv('a', '10:00:00', day: 2, seconds: 3600), tv('b', '10:30:00', day: 2, seconds: 600)],
    );
    expect(blocks.first.cutAtSecond, at(10, 30));
    expect(blocks.first.isOnAirAt(at(10, 40)), isFalse);
  });

  test('a late programme from the evening before shows past midnight', () {
    final blocks = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('late', '23:30:00', day: 1, seconds: 3600)]);
    expect(blocks.single.startSecond, -1800);
    expect(blocks.single.endSecond, 1800);
  });

  test('a radio live slot labels the time without cutting a recording', () {
    final blocks = blocksForDay(
      tuesday,
      GuideChannel.radio,
      radio: [
        RadioScheduleEntry.fromJson({
          'id': 'rec', 'title': 'Teaching', 'is_live': false, 'day_of_week': 2,
          'start_time': '18:00:00', 'duration_seconds': 3600,
        }),
        RadioScheduleEntry.fromJson({
          'id': 'live', 'title': 'Evening prayer', 'is_live': true, 'day_of_week': 2,
          'start_time': '18:30:00', 'duration_minutes': 60,
        }),
      ],
    );
    expect(blocks.first.cutAtSecond, isNull);
    expect(blocks.last.isLive, isTrue);
    expect(blocks.last.lengthSeconds, 3600);
  });

  group('placing a drop', () {
    // A 3:43 song at 19:55:00, ending 19:58:43.
    final List<GuideBlock> day = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('a', '19:55:00', day: 2, seconds: 223)]);

    test('lands on a whole minute in free time', () => expect(placeStart(at(12, 7, 20), 200, day), at(12, 7)));

    test('the next song follows straight on, to the second', () {
      expect(placeStart(at(20, 1), 200, day), at(19, 58, 43));
    });

    test('dropped on top of a programme, it goes straight after it, never over it', () {
      expect(placeStart(at(19, 56), 200, day), at(19, 58, 43));
    });

    test('songs dropped one after another line up end to end', () {
      final List<GuideBlock> two = [
        ...day,
        GuideBlock(id: 'b', channel: GuideChannel.tv, title: 'B', startSecond: at(19, 58, 43), lengthSeconds: 200, lengthKnown: true, weekly: true),
      ];
      expect(placeStart(at(19, 56), 180, two), at(20, 2, 3));
    });

    test('ends exactly where the next one starts when dropped just before it', () {
      expect(placeStart(at(19, 51), 180, day), at(19, 52));
    });

    test('a moved programme ignores itself', () {
      expect(placeStart(at(19, 56), 223, day, ignoreId: 'a'), at(19, 56));
    });

    test('nothing past midnight', () {
      final late = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('z', '23:00:00', day: 2, seconds: 3600)]);
      expect(placeStart(at(23, 10), 600, late), isNull);
    });
  });

  group('the playlist', () {
    final PlaylistBlock testimony = PlaylistBlock(
      mediaItemId: 'm9',
      title: 'Healed',
      sectionName: 'Testimonies',
      startsAt: DateTime(2026, 12, 8, 14, 3, 10),
      endsAt: DateTime(2026, 12, 8, 14, 5),
    );

    test('a planned video sits at its exact time with its section', () {
      final GuideBlock b = playlistBlocksForDay(tuesday, [testimony]).single;
      expect(b.startSecond, at(14, 3, 10));
      expect(b.lengthSeconds, 110);
      expect(b.sectionName, 'Testimonies');
      expect(b.playlist, isTrue);
      expect(b.mediaItemId, 'm9');
    });

    test('one that started the evening before shows past midnight', () {
      final GuideBlock b = playlistBlocksForDay(tuesday, [
        PlaylistBlock(mediaItemId: 'm', title: 't', startsAt: DateTime(2026, 12, 7, 23, 59), endsAt: DateTime(2026, 12, 8, 0, 1)),
      ]).single;
      expect(b.startSecond, -60);
    });

    test('playlist blocks never push a dropped programme', () {
      final List<GuideBlock> blocks = playlistBlocksForDay(tuesday, [testimony]);
      expect(placeStart(at(14, 4), 60, blocks), at(14, 4));
    });
  });

  test('times and lengths read naturally', () {
    expect(hhmm(at(19, 5)), '19:05');
    expect(hhmm(-1800), '23:30');
    expect(hhmmss(at(19, 58, 43)), '19:58:43');
    expect(clockTime(at(20, 0)), '20:00');
    expect(duration(223), '3:43');
    expect(duration(2520), '42:00');
    expect(duration(3900), '1:05:00');
  });
}
