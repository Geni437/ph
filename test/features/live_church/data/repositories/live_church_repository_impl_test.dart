import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/live_church/data/datasources/live_church_remote_datasource.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/sermon.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockLiveChurchRemoteDataSource extends Mock
    implements LiveChurchRemoteDataSource {}

void main() {
  group('LiveChurchRepositoryImpl (unconfigured — null datasource)', () {
    final repository = LiveChurchRepositoryImpl(null);

    test('getSermons returns a network Failure', () async {
      final result = await repository.getSermons();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getSermon returns a network Failure', () async {
      final result = await repository.getSermon('s1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getCategories returns a network Failure', () async {
      final result = await repository.getCategories();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getPlaybackHistory returns a network Failure', () async {
      final result = await repository.getPlaybackHistory('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('savePlaybackProgress returns a network Failure', () async {
      final result = await repository.savePlaybackProgress(
        userId: 'u1',
        sermonId: 's1',
        positionSeconds: 10,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getBookmarkedSermons returns a network Failure', () async {
      final result = await repository.getBookmarkedSermons('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('addBookmark returns a network Failure', () async {
      final result = await repository.addBookmark(
        userId: 'u1',
        sermonId: 's1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('removeBookmark returns a network Failure', () async {
      final result = await repository.removeBookmark(
        userId: 'u1',
        sermonId: 's1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createSermon returns a network Failure', () async {
      final result = await repository.createSermon({'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateSermon returns a network Failure', () async {
      final result = await repository.updateSermon('s1', {'title': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteSermon returns a network Failure', () async {
      final result = await repository.deleteSermon('s1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('LiveChurchRepositoryImpl (configured — mocked datasource)', () {
    late MockLiveChurchRemoteDataSource mockDataSource;
    late LiveChurchRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockLiveChurchRemoteDataSource();
      repository = LiveChurchRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getSermonRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getSermons();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful sermon row into the domain entity', () async {
      when(() => mockDataSource.getSermonRow('s1')).thenAnswer(
        (_) async => {
          'id': 's1',
          'title': 'Grace Abounds',
          'published_at': '2026-01-04T00:00:00.000Z',
          'description': null,
          'speaker': 'Pastor John',
          'series': null,
          'category_id': 'c1',
          'thumbnail_url': null,
          'video_url': null,
          'audio_url': 'https://example.com/grace.mp3',
          'duration_seconds': 2400,
          'categories': {'name': 'Sunday Service'},
        },
      );

      final result = await repository.getSermon('s1');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.title, 'Grace Abounds');
      expect(result.dataOrNull?.categoryName, 'Sunday Service');
      expect(result.dataOrNull?.hasAudio, isTrue);
      expect(result.dataOrNull?.hasVideo, isFalse);
      expect(result.dataOrNull?.isFeatured, isFalse);
    });

    test('maps is_featured: true through to the domain entity', () async {
      when(() => mockDataSource.getSermonRow('s1')).thenAnswer(
        (_) async => {
          'id': 's1',
          'title': 'Grace Abounds',
          'published_at': '2026-01-04T00:00:00.000Z',
          'description': null,
          'speaker': null,
          'series': null,
          'category_id': null,
          'thumbnail_url': null,
          'video_url': null,
          'audio_url': null,
          'duration_seconds': null,
          'is_featured': true,
          'categories': null,
        },
      );

      final result = await repository.getSermon('s1');

      expect(result.dataOrNull?.isFeatured, isTrue);
    });

    test('createSermon forwards data to the datasource', () async {
      when(() => mockDataSource.insertSermon(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.createSermon({'title': 'New Sermon'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.insertSermon({'title': 'New Sermon'}),
      ).called(1);
    });

    test('updateSermon forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateSermonRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateSermon('s1', {'title': 'Edited'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateSermonRow('s1', {'title': 'Edited'}),
      ).called(1);
    });

    test('deleteSermon forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteSermonRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteSermon('s1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteSermonRow('s1')).called(1);
    });

    test(
      'getPlaybackHistory filters out rows whose joined sermon is null',
      () async {
        when(() => mockDataSource.getPlaybackHistoryRows('u1')).thenAnswer(
          (_) async => [
            {
              'sermons': null,
              'position_seconds': 10,
              'duration_seconds': 100,
              'updated_at': '2026-01-05T00:00:00.000Z',
            },
            {
              'sermons': {
                'id': 's1',
                'title': 'Grace Abounds',
                'published_at': '2026-01-04T00:00:00.000Z',
                'description': null,
                'speaker': null,
                'series': null,
                'category_id': null,
                'thumbnail_url': null,
                'video_url': null,
                'audio_url': null,
                'duration_seconds': null,
                'categories': null,
              },
              'position_seconds': 600,
              'duration_seconds': 2400,
              'updated_at': '2026-01-06T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getPlaybackHistory('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, hasLength(1));
        expect(result.dataOrNull?.first.sermon.id, 's1');
      },
    );
  });
}
