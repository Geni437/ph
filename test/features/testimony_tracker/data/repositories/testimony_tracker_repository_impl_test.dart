import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/datasources/testimony_tracker_remote_datasource.dart';
import 'package:kingdom_platform/features/testimony_tracker/data/repositories/testimony_tracker_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockTestimonyTrackerRemoteDataSource extends Mock
    implements TestimonyTrackerRemoteDataSource {}

void main() {
  group('TestimonyTrackerRepositoryImpl (unconfigured — null datasource)', () {
    final repository = TestimonyTrackerRepositoryImpl(null);

    test('getMyTestimonies returns a network Failure', () async {
      final result = await repository.getMyTestimonies('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getPublicTestimonies returns a network Failure', () async {
      final result = await repository.getPublicTestimonies();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getTestimoniesForReview returns a network Failure', () async {
      final result = await repository.getTestimoniesForReview();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createTestimony returns a network Failure', () async {
      final result = await repository.createTestimony(
        userId: 'u1',
        description: 'test',
        isPublic: true,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateTestimony returns a network Failure', () async {
      final result = await repository.updateTestimony(
        id: 't1',
        description: 'test',
        isPublic: true,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteTestimony returns a network Failure', () async {
      final result = await repository.deleteTestimony('t1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('approveTestimony returns a network Failure', () async {
      final result = await repository.approveTestimony('t1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('TestimonyTrackerRepositoryImpl (configured — mocked datasource)', () {
    late MockTestimonyTrackerRemoteDataSource mockDataSource;
    late TestimonyTrackerRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockTestimonyTrackerRemoteDataSource();
      repository = TestimonyTrackerRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getMyTestimonyRows('u1')).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getMyTestimonies('u1');

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful own-testimony row into the domain entity', () async {
      when(() => mockDataSource.getMyTestimonyRows('u1')).thenAnswer(
        (_) async => [
          {
            'id': 't1',
            'title': 'Healed',
            'description': 'A testimony.',
            'is_public': true,
            'is_approved': false,
            'created_at': '2026-08-10T00:00:00.000Z',
          },
        ],
      );

      final result = await repository.getMyTestimonies('u1');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.title, 'Healed');
      expect(result.dataOrNull?.single.isApproved, isFalse);
    });

    test(
      'maps a community row (with profiles join) into CommunityTestimony',
      () async {
        when(() => mockDataSource.getPublicTestimonyRows()).thenAnswer(
          (_) async => [
            {
              'id': 't2',
              'title': null,
              'description': 'A public testimony.',
              'is_approved': true,
              'profiles': {'display_name': 'Jane Doe'},
              'created_at': '2026-08-09T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getPublicTestimonies();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.posterName, 'Jane Doe');
      },
    );

    test(
      'falls back to "Member" when the profiles join is null',
      () async {
        when(() => mockDataSource.getPublicTestimonyRows()).thenAnswer(
          (_) async => [
            {
              'id': 't3',
              'title': null,
              'description': 'A public testimony.',
              'is_approved': true,
              'profiles': null,
              'created_at': '2026-08-09T00:00:00.000Z',
            },
          ],
        );

        final result = await repository.getPublicTestimonies();

        expect(result.dataOrNull?.single.posterName, 'Member');
      },
    );

    test('createTestimony sends the given userId to the datasource', () async {
      when(
        () => mockDataSource.insertTestimony(
          userId: 'u1',
          description: 'test',
          isPublic: true,
        ),
      ).thenAnswer((_) async {});

      final result = await repository.createTestimony(
        userId: 'u1',
        description: 'test',
        isPublic: true,
      );

      expect(result.isSuccess, isTrue);
    });
  });
}
