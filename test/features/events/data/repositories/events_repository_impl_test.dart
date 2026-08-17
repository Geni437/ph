import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/events/data/datasources/events_remote_datasource.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_rsvp.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockEventsRemoteDataSource extends Mock
    implements EventsRemoteDataSource {}

void main() {
  group('EventsRepositoryImpl (unconfigured — null datasource)', () {
    final repository = EventsRepositoryImpl(null);

    test('getEvents returns a network Failure', () async {
      final result = await repository.getEvents();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getEvent returns a network Failure', () async {
      final result = await repository.getEvent('e1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getEventCategories returns a network Failure', () async {
      final result = await repository.getEventCategories();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyRsvp returns a network Failure', () async {
      final result = await repository.getMyRsvp(userId: 'u1', eventId: 'e1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyUpcomingEvents returns a network Failure', () async {
      final result = await repository.getMyUpcomingEvents('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('setRsvp returns a network Failure', () async {
      final result = await repository.setRsvp(
        userId: 'u1',
        eventId: 'e1',
        status: RsvpStatus.going,
        guestCount: 0,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllEvents returns a network Failure', () async {
      final result = await repository.getAllEvents();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createEvent returns a network Failure', () async {
      final result = await repository.createEvent({'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateEvent returns a network Failure', () async {
      final result = await repository.updateEvent('e1', {'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteEvent returns a network Failure', () async {
      final result = await repository.deleteEvent('e1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('EventsRepositoryImpl (configured — mocked datasource)', () {
    late MockEventsRemoteDataSource mockDataSource;
    late EventsRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockEventsRemoteDataSource();
      repository = EventsRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getEventRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getEvents();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful event row into the domain entity', () async {
      when(() => mockDataSource.getEventRow('e1')).thenAnswer(
        (_) async => {
          'id': 'e1',
          'title': 'Youth Night',
          'starts_at': '2026-09-01T18:30:00.000Z',
          'ends_at': null,
          'description': null,
          'location': 'Youth Center',
          'image_url': null,
          'category_id': 'c1',
          'event_categories': {'name': 'Youth'},
        },
      );

      final result = await repository.getEvent('e1');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.title, 'Youth Night');
      expect(result.dataOrNull?.categoryName, 'Youth');
    });

    test(
      'getMyRsvp maps a null row to a null EventRsvp (no response yet)',
      () async {
        when(
          () => mockDataSource.getMyRsvpRow(userId: 'u1', eventId: 'e1'),
        ).thenAnswer((_) async => null);

        final result = await repository.getMyRsvp(
          userId: 'u1',
          eventId: 'e1',
        );

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isNull);
      },
    );

    test(
      'getMyUpcomingEvents filters out rows whose joined event is null '
      'or already in the past',
      () async {
        when(() => mockDataSource.getMyGoingRsvpRows('u1')).thenAnswer(
          (_) async => [
            {'events': null},
            {
              'events': {
                'id': 'past',
                'title': 'Old Event',
                'starts_at': '2000-01-01T00:00:00.000Z',
                'ends_at': null,
                'description': null,
                'location': null,
                'image_url': null,
                'category_id': null,
                'event_categories': null,
              },
            },
            {
              'events': {
                'id': 'e1',
                'title': 'Youth Night',
                'starts_at': '2999-09-01T18:30:00.000Z',
                'ends_at': null,
                'description': null,
                'location': 'Youth Center',
                'image_url': null,
                'category_id': null,
                'event_categories': null,
              },
            },
          ],
        );

        final result = await repository.getMyUpcomingEvents('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, hasLength(1));
        expect(result.dataOrNull?.first.id, 'e1');
      },
    );

    test('createEvent forwards data to the datasource', () async {
      when(() => mockDataSource.insertEvent(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createEvent({'title': 'New Event'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertEvent({'title': 'New Event'}),
      ).called(1);
    });

    test('updateEvent forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateEventRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateEvent('e1', {'title': 'Edited'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateEventRow('e1', {'title': 'Edited'}),
      ).called(1);
    });

    test('deleteEvent forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteEventRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteEvent('e1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteEventRow('e1')).called(1);
    });
  });
}
