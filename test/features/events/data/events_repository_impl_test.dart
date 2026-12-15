import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/events/data/datasources/events_remote_datasource.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/church_event.dart';
import 'package:mocktail/mocktail.dart';

class MockEventsRemoteDataSource extends Mock implements EventsRemoteDataSource {}

final DateTime _now = DateTime.utc(2026, 12, 15, 12);

Map<String, dynamic> _row({
  String id = 'e1',
  DateTime? startsAt,
  DateTime? endsAt,
  String? location = 'Main hall',
  String? address = '1 Church St, Windhoek',
  String? mapUrl,
  bool published = true,
}) => {
  'id': id,
  'title': 'Youth night',
  'description': 'Worship and games',
  'starts_at': (startsAt ?? _now.add(const Duration(days: 2))).toIso8601String(),
  'ends_at': endsAt?.toIso8601String(),
  'location': location,
  'address': address,
  'map_url': mapUrl,
  'image_url': null,
  'is_published': published,
};

ChurchEvent _event({String? location, String? address, String? mapUrl}) => ChurchEvent(
  id: 'e1',
  title: 'Youth night',
  startsAt: _now,
  location: location,
  address: address,
  mapUrl: mapUrl,
);

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  test('null datasource → every call is a NetworkFailure', () async {
    final EventsRepositoryImpl repo = EventsRepositoryImpl(null);
    expect((await repo.upcoming()).failureOrNull, isA<NetworkFailure>());
    expect((await repo.event('e1')).failureOrNull, isA<NetworkFailure>());
    expect((await repo.allEvents()).failureOrNull, isA<NetworkFailure>());
    expect((await repo.setRsvp('e1', 'u1', RsvpStatus.going, 0)).failureOrNull, isA<NetworkFailure>());
  });

  group('with a datasource', () {
    late MockEventsRemoteDataSource ds;
    late EventsRepositoryImpl repo;

    setUp(() {
      ds = MockEventsRemoteDataSource();
      repo = EventsRepositoryImpl(ds);
    });

    test('an event row maps place, link and counts', () async {
      when(() => ds.publishedRows(since: any(named: 'since')))
          .thenAnswer((_) async => [_row(mapUrl: 'https://maps.example/x')]);
      when(() => ds.goingCounts(['e1'])).thenAnswer((_) async => {'e1': (going: 4, guests: 3)});
      final ChurchEvent e = (await repo.upcoming(now: _now)).dataOrNull!.single;
      expect((e.title, e.location, e.address, e.mapUrl, e.goingCount, e.guestCount),
          ('Youth night', 'Main hall', '1 Church St, Windhoek', 'https://maps.example/x', 4, 3));
    });

    test('upcoming hides events that have ended, soonest first', () async {
      when(() => ds.publishedRows(since: any(named: 'since'))).thenAnswer((_) async => [
        _row(id: 'later', startsAt: _now.add(const Duration(days: 9))),
        _row(id: 'over', startsAt: _now.subtract(const Duration(hours: 5))),
        _row(id: 'now', startsAt: _now.subtract(const Duration(hours: 1))),
        _row(id: 'long', startsAt: _now.subtract(const Duration(days: 2)), endsAt: _now.add(const Duration(hours: 4))),
      ]);
      when(() => ds.goingCounts(any())).thenAnswer((_) async => {});
      final List<ChurchEvent> events = (await repo.upcoming(now: _now)).dataOrNull!;
      expect(events.map((e) => e.id), ['long', 'now', 'later']);
    });

    test("can't go sends zero guests", () async {
      when(() => ds.upsertRsvp(any())).thenAnswer((_) async {});
      await repo.setRsvp('e1', 'u1', RsvpStatus.notGoing, 3);
      verify(() => ds.upsertRsvp({'event_id': 'e1', 'user_id': 'u1', 'status': 'not_going', 'guest_count': 0})).called(1);
    });

    test('guests are kept between 0 and 10', () async {
      when(() => ds.upsertRsvp(any())).thenAnswer((_) async {});
      await repo.setRsvp('e1', 'u1', RsvpStatus.going, 14);
      await repo.setRsvp('e1', 'u1', RsvpStatus.going, -2);
      verify(() => ds.upsertRsvp({'event_id': 'e1', 'user_id': 'u1', 'status': 'going', 'guest_count': 10})).called(1);
      verify(() => ds.upsertRsvp({'event_id': 'e1', 'user_id': 'u1', 'status': 'going', 'guest_count': 0})).called(1);
    });

    test('my answer maps status and guests', () async {
      when(() => ds.myRsvpRow('e1', 'u1')).thenAnswer((_) async => {'event_id': 'e1', 'status': 'going', 'guest_count': 2});
      final MyRsvp? rsvp = (await repo.myRsvp('e1', 'u1')).dataOrNull;
      expect((rsvp!.status, rsvp.guestCount), (RsvpStatus.going, 2));
    });

    test('a blank title is refused', () async {
      final result = await repo.saveEvent(EventDraft(title: '  ', startsAt: _now));
      expect(result.failureOrNull, const Failure.validation(message: 'Give the event a title.'));
      verifyNever(() => ds.insertEvent(any()));
    });

    test('an end before the start is refused', () async {
      final result = await repo.saveEvent(EventDraft(title: 'Youth night', startsAt: _now, endsAt: _now.subtract(const Duration(hours: 1))));
      expect(result.failureOrNull, const Failure.validation(message: 'The end must be after the start.'));
    });

    test('a map link must be a web link', () async {
      final result = await repo.saveEvent(EventDraft(title: 'Youth night', startsAt: _now, mapUrl: 'maps.example/x'));
      expect(result.failureOrNull, const Failure.validation(message: 'The map link must start with http:// or https://'));
    });

    test('a new event is saved trimmed, blanks as null', () async {
      when(() => ds.insertEvent(any())).thenAnswer((_) async {});
      await repo.saveEvent(EventDraft(title: ' Youth night ', startsAt: _now, location: ' ', isPublished: true));
      final Map<String, dynamic> row = verify(() => ds.insertEvent(captureAny())).captured.single as Map<String, dynamic>;
      expect(row['title'], 'Youth night');
      expect(row['location'], isNull);
      expect(row['is_published'], isTrue);
    });

    test('the admin list counts every answer', () async {
      when(() => ds.allEventRows()).thenAnswer((_) async => [
        {
          ..._row(published: false),
          'event_rsvps': [
            {'status': 'going', 'guest_count': 2, 'attended': true},
            {'status': 'going', 'guest_count': 0, 'attended': false},
            // Ticked as came, then switched to Can't go: not counted as came.
            {'status': 'not_going', 'guest_count': 0, 'attended': true},
          ],
        },
      ]);
      final ChurchEvent e = (await repo.allEvents()).dataOrNull!.single;
      expect((e.goingCount, e.guestCount, e.notGoingCount, e.cameCount, e.isPublished), (2, 2, 1, 1, false));
    });
  });

  group('directions', () {
    test('prefer the map link, then the address, then the place', () {
      expect(directionsUri(_event(mapUrl: 'https://maps.example/x', address: 'A', location: 'L')), Uri.parse('https://maps.example/x'));
      expect(directionsUri(_event(address: '1 Church St', location: 'Main hall'))!.queryParameters['query'], '1 Church St');
      expect(directionsUri(_event(location: 'Main hall'))!.queryParameters['query'], 'Main hall');
    });

    test('no place means no directions', () {
      expect(directionsUri(_event()), isNull);
      expect(directionsUri(_event(location: '  ')), isNull);
    });

    test('a non-web map link is ignored', () {
      expect(directionsUri(_event(mapUrl: 'javascript:alert(1)', location: 'Main hall'))!.host, 'www.google.com');
    });
  });
}
