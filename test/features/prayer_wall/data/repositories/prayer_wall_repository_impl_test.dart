import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer_wall/data/datasources/prayer_wall_remote_datasource.dart';
import 'package:kingdom_platform/features/prayer_wall/data/repositories/prayer_wall_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockPrayerWallRemoteDataSource extends Mock
    implements PrayerWallRemoteDataSource {}

void main() {
  group('PrayerWallRepositoryImpl (unconfigured — null datasource)', () {
    final repository = PrayerWallRepositoryImpl(null);

    test('getWallPosts returns a network Failure', () async {
      final result = await repository.getWallPosts();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyReaction returns a network Failure', () async {
      final result = await repository.getMyReaction(
        postId: 'w1',
        userId: 'u1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('submitPost returns a network Failure', () async {
      final result = await repository.submitPost(
        userId: 'u1',
        message: 'test',
        isAnonymous: false,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('addReaction returns a network Failure', () async {
      final result = await repository.addReaction(
        postId: 'w1',
        userId: 'u1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deletePost returns a network Failure', () async {
      final result = await repository.deletePost('w1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('PrayerWallRepositoryImpl (configured — mocked datasource)', () {
    late MockPrayerWallRemoteDataSource mockDataSource;
    late PrayerWallRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockPrayerWallRemoteDataSource();
      repository = PrayerWallRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getWallPostRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getWallPosts();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test(
      'maps a non-anonymous post row (with joined profile + reaction '
      'count) into the domain entity',
      () async {
        when(() => mockDataSource.getWallPostRows()).thenAnswer(
          (_) async => [
            {
              'id': 'w1',
              'message': 'Grateful for this community.',
              'is_anonymous': false,
              'created_at': '2026-08-01T00:00:00.000Z',
              'profiles': {'display_name': 'Jane Doe'},
              'prayer_wall_reactions': [
                {'count': 3},
              ],
            },
          ],
        );

        final result = await repository.getWallPosts();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.posterName, 'Jane Doe');
        expect(result.dataOrNull?.single.prayingCount, 3);
      },
    );

    test(
      'maps an anonymous post row (null joined profile) to a null '
      'posterName rather than throwing',
      () async {
        when(() => mockDataSource.getWallPostRows()).thenAnswer(
          (_) async => [
            {
              'id': 'w2',
              'message': 'Please pray for healing.',
              'is_anonymous': true,
              'created_at': '2026-08-02T00:00:00.000Z',
              'profiles': null,
              'prayer_wall_reactions': [
                {'count': 0},
              ],
            },
          ],
        );

        final result = await repository.getWallPosts();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.posterName, isNull);
        expect(result.dataOrNull?.single.prayingCount, 0);
      },
    );

    test(
      'getMyReaction maps a null row to false (never reacted)',
      () async {
        when(
          () => mockDataSource.getMyReactionRow(postId: 'w1', userId: 'u1'),
        ).thenAnswer((_) async => null);

        final result = await repository.getMyReaction(
          postId: 'w1',
          userId: 'u1',
        );

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull, isFalse);
      },
    );
  });
}
