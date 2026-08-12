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
  });
}
