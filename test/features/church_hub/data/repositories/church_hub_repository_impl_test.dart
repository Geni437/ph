import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/church_hub/data/datasources/church_hub_remote_datasource.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockChurchHubRemoteDataSource extends Mock
    implements ChurchHubRemoteDataSource {}

void main() {
  group('ChurchHubRepositoryImpl (unconfigured — null datasource)', () {
    final repository = ChurchHubRepositoryImpl(null);

    test('getDailyVerse returns a network Failure', () async {
      final result = await repository.getDailyVerse();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getDailyDeclaration returns a network Failure', () async {
      final result = await repository.getDailyDeclaration();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAnnouncements returns a network Failure', () async {
      final result = await repository.getAnnouncements();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getServiceTimes returns a network Failure', () async {
      final result = await repository.getServiceTimes();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getUpcomingEvents returns a network Failure', () async {
      final result = await repository.getUpcomingEvents();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getFeaturedSermon returns a network Failure', () async {
      final result = await repository.getFeaturedSermon();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getPrayerFocus returns a network Failure', () async {
      final result = await repository.getPrayerFocus();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getLiveStreamStatus returns a network Failure', () async {
      final result = await repository.getLiveStreamStatus();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllAnnouncements returns a network Failure', () async {
      final result = await repository.getAllAnnouncements();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createAnnouncement returns a network Failure', () async {
      final result = await repository.createAnnouncement({'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateAnnouncement returns a network Failure', () async {
      final result = await repository.updateAnnouncement('a1', {
        'title': 'New',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteAnnouncement returns a network Failure', () async {
      final result = await repository.deleteAnnouncement('a1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllDailyContent returns a network Failure', () async {
      final result = await repository.getAllDailyContent();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createDailyContent returns a network Failure', () async {
      final result = await repository.createDailyContent({'body': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateDailyContent returns a network Failure', () async {
      final result = await repository.updateDailyContent('d1', {
        'body': 'New',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteDailyContent returns a network Failure', () async {
      final result = await repository.deleteDailyContent('d1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllPrayerFocus returns a network Failure', () async {
      final result = await repository.getAllPrayerFocus();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createPrayerFocus returns a network Failure', () async {
      final result = await repository.createPrayerFocus({'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updatePrayerFocus returns a network Failure', () async {
      final result = await repository.updatePrayerFocus('p1', {
        'title': 'New',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deletePrayerFocus returns a network Failure', () async {
      final result = await repository.deletePrayerFocus('p1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllServiceTimes returns a network Failure', () async {
      final result = await repository.getAllServiceTimes();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createServiceTime returns a network Failure', () async {
      final result = await repository.createServiceTime({'label': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateServiceTime returns a network Failure', () async {
      final result = await repository.updateServiceTime('s1', {
        'label': 'New',
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteServiceTime returns a network Failure', () async {
      final result = await repository.deleteServiceTime('s1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateLiveStreamStatus returns a network Failure', () async {
      final result = await repository.updateLiveStreamStatus({
        'is_live': true,
      });
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('ChurchHubRepositoryImpl (configured — mocked datasource)', () {
    late MockChurchHubRemoteDataSource mockDataSource;
    late ChurchHubRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockChurchHubRemoteDataSource();
      repository = ChurchHubRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getAnnouncementRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getAnnouncements();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful row into the domain entity', () async {
      when(() => mockDataSource.getLiveStreamStatusRow()).thenAnswer(
        (_) async => {
          'is_live': true,
          'title': 'Sunday Service',
          'thumbnail_url': null,
        },
      );

      final result = await repository.getLiveStreamStatus();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.isLive, isTrue);
      expect(result.dataOrNull?.title, 'Sunday Service');
    });

    test('createAnnouncement forwards data to the datasource', () async {
      when(() => mockDataSource.insertAnnouncement(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createAnnouncement({
        'title': 'New Announcement',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertAnnouncement({'title': 'New Announcement'}),
      ).called(1);
    });

    test('updateAnnouncement forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateAnnouncementRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateAnnouncement('a1', {
        'title': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateAnnouncementRow('a1', {'title': 'Edited'}),
      ).called(1);
    });

    test('deleteAnnouncement forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteAnnouncementRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteAnnouncement('a1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteAnnouncementRow('a1')).called(1);
    });

    test('maps a successful daily_content row into the domain entity', () async {
      when(() => mockDataSource.getAllDailyContentRows()).thenAnswer(
        (_) async => [
          {
            'id': 'd1',
            'kind': 'verse',
            'content_date': '2026-01-04',
            'body': 'For God so loved the world...',
            'reference': 'John 3:16',
          },
        ],
      );

      final result = await repository.getAllDailyContent();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.id, 'd1');
      expect(result.dataOrNull?.single.reference, 'John 3:16');
    });

    test('createDailyContent forwards data to the datasource', () async {
      when(() => mockDataSource.insertDailyContent(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createDailyContent({'body': 'New'});

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.insertDailyContent({'body': 'New'})).called(1);
    });

    test('updateDailyContent forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateDailyContentRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateDailyContent('d1', {
        'body': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateDailyContentRow('d1', {'body': 'Edited'}),
      ).called(1);
    });

    test('deleteDailyContent forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteDailyContentRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteDailyContent('d1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteDailyContentRow('d1')).called(1);
    });

    test('maps a successful prayer_focus row into the domain entity', () async {
      when(() => mockDataSource.getAllPrayerFocusRows()).thenAnswer(
        (_) async => [
          {
            'id': 'p1',
            'week_start': '2026-01-05',
            'title': 'A Week of Thanksgiving',
            'body': 'Let us give thanks.',
          },
        ],
      );

      final result = await repository.getAllPrayerFocus();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.id, 'p1');
      expect(result.dataOrNull?.single.title, 'A Week of Thanksgiving');
    });

    test('createPrayerFocus forwards data to the datasource', () async {
      when(() => mockDataSource.insertPrayerFocus(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createPrayerFocus({'title': 'New'});

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.insertPrayerFocus({'title': 'New'})).called(1);
    });

    test('updatePrayerFocus forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updatePrayerFocusRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updatePrayerFocus('p1', {
        'title': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updatePrayerFocusRow('p1', {'title': 'Edited'}),
      ).called(1);
    });

    test('deletePrayerFocus forwards the id to the datasource', () async {
      when(() => mockDataSource.deletePrayerFocusRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deletePrayerFocus('p1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deletePrayerFocusRow('p1')).called(1);
    });

    test('maps a successful service_time row into the domain entity', () async {
      when(() => mockDataSource.getAllServiceTimeRows()).thenAnswer(
        (_) async => [
          {
            'id': 's1',
            'label': 'Sunday Worship',
            'day_of_week': 0,
            'start_time': '09:00:00',
            'location': 'Main Sanctuary',
            'is_active': false,
            'sort_order': 2,
          },
        ],
      );

      final result = await repository.getAllServiceTimes();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.isActive, isFalse);
      expect(result.dataOrNull?.single.sortOrder, 2);
    });

    test('createServiceTime forwards data to the datasource', () async {
      when(() => mockDataSource.insertServiceTime(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createServiceTime({'label': 'New'});

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.insertServiceTime({'label': 'New'})).called(1);
    });

    test('updateServiceTime forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateServiceTimeRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateServiceTime('s1', {
        'label': 'Edited',
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateServiceTimeRow('s1', {'label': 'Edited'}),
      ).called(1);
    });

    test('deleteServiceTime forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteServiceTimeRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteServiceTime('s1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteServiceTimeRow('s1')).called(1);
    });

    test('updateLiveStreamStatus forwards data to the datasource', () async {
      when(() => mockDataSource.updateLiveStreamStatusRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.updateLiveStreamStatus({
        'is_live': true,
      });

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateLiveStreamStatusRow({'is_live': true}),
      ).called(1);
    });
  });
}
