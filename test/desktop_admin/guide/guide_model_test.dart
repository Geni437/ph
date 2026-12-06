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

void main() {
  // Tuesday 8 December 2026 (weekday 2 in the schedule's Sunday = 0 numbering).
  final DateTime tuesday = DateTime(2026, 12, 8);

  test('a day shows its weekly and one-off programmes in order, at their lengths', () {
    final blocks = blocksForDay(
      tuesday,
      GuideChannel.tv,
      tv: [
        tv('b', '19:00:00', day: 2, seconds: 2700),
        tv('a', '08:00:00', date: '2026-12-08', seconds: 600),
        tv('x', '09:00:00', day: 3, seconds: 600), // Wednesday: not shown
      ],
    );
    expect(blocks.map((b) => b.id), ['a', 'b']);
    expect(blocks.last.startMinute, 19 * 60);
    expect(blocks.last.lengthMinutes, 45);
    expect(blocks.first.weekly, isFalse);
  });

  test('an unmeasured file is drawn at 30 minutes and says so', () {
    final b = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('a', '10:00:00', day: 2)]).single;
    expect(b.lengthMinutes, unknownLengthMinutes);
    expect(b.lengthKnown, isFalse);
  });

  test('the next programme cuts the one before it off', () {
    final blocks = blocksForDay(
      tuesday,
      GuideChannel.tv,
      tv: [tv('a', '10:00:00', day: 2, seconds: 3600), tv('b', '10:30:00', day: 2, seconds: 600)],
    );
    expect(blocks.first.cutAtMinute, 10 * 60 + 30);
    expect(blocks.first.isOnAirAt(10 * 60 + 40), isFalse);
    expect(blocks.last.isOnAirAt(10 * 60 + 35), isTrue);
  });

  test('a late programme from the evening before shows past midnight', () {
    final blocks = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('late', '23:30:00', day: 1, seconds: 3600)]);
    expect(blocks.single.startMinute, -30);
    expect(blocks.single.endMinute, 30);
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
    expect(blocks.first.cutAtMinute, isNull);
    expect(blocks.last.isLive, isTrue);
    expect(blocks.last.lengthMinutes, 60);
  });

  group('snapping a drop', () {
    final List<GuideBlock> day = blocksForDay(tuesday, GuideChannel.tv, tv: [tv('a', '10:00:00', day: 2, seconds: 2700)]);

    test('lands on a 5-minute grid', () => expect(snapStart(12 * 60 + 7, 30, day), 12 * 60 + 5));

    test('joins straight after the programme before it', () {
      expect(snapStart(10 * 60 + 52, 30, day), 10 * 60 + 45);
    });

    test('ends exactly where the next one starts', () {
      expect(snapStart(9 * 60 + 25, 30, day), 9 * 60 + 30);
    });

    test('a moved programme ignores its own edges', () {
      expect(snapStart(10 * 60 + 47, 45, day, ignoreId: 'a'), 10 * 60 + 45);
      expect(snapStart(10 * 60 + 52, 45, day, ignoreId: 'a'), 10 * 60 + 50);
    });

    test('stays within the day', () => expect(snapStart(-20, 30, const []), 0));
  });

  test('times and lengths read naturally', () {
    expect(hhmm(19 * 60 + 5), '19:05');
    expect(hhmm(-30), '23:30');
    expect(lengthWords(45), '45 min');
    expect(lengthWords(90), '1 h 30 min');
    expect(lengthWords(120), '2 h');
  });
}
