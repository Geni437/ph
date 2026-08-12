import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/prayer_requests/data/datasources/prayer_requests_remote_datasource.dart';
import 'package:kingdom_platform/features/prayer_requests/data/repositories/prayer_requests_repository_impl.dart';
import 'package:kingdom_platform/features/prayer_requests/domain/entities/prayer_request_status.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockPrayerRequestsRemoteDataSource extends Mock
    implements PrayerRequestsRemoteDataSource {}

void main() {
  group('PrayerRequestsRepositoryImpl (unconfigured — null datasource)', () {
    final repository = PrayerRequestsRepositoryImpl(null);

    test('submitRequest returns a network Failure', () async {
      final result = await repository.submitRequest(
        userId: 'u1',
        message: 'test',
        isAnonymous: false,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getMyPrayerRequests returns a network Failure', () async {
      final result = await repository.getMyPrayerRequests('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getPrayerRequestsForReview returns a network Failure', () async {
      final result = await repository.getPrayerRequestsForReview();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateStatus returns a network Failure', () async {
      final result = await repository.updateStatus(
        id: 'pr1',
        status: PrayerRequestStatus.praying,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('submitReply returns a network Failure', () async {
      final result = await repository.submitReply(
        id: 'pr1',
        reply: 'reply',
        repliedBy: 'admin1',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('PrayerRequestsRepositoryImpl (configured — mocked datasource)', () {
    late MockPrayerRequestsRemoteDataSource mockDataSource;
    late PrayerRequestsRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockPrayerRequestsRemoteDataSource();
      repository = PrayerRequestsRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getMyPrayerRequestRows('u1')).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getMyPrayerRequests('u1');

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test(
      'maps a successful my-request row (with ministry join) into the '
      'domain entity',
      () async {
        when(() => mockDataSource.getMyPrayerRequestRows('u1')).thenAnswer(
          (_) async => [
            {
              'id': 'pr1',
              'message': 'Please pray for my family.',
              'status': 'praying',
              'created_at': '2026-08-01T00:00:00.000Z',
              'ministry_id': 'm1',
              'ministries': {'name': 'Worship Team'},
              'admin_reply': null,
              'replied_at': null,
            },
          ],
        );

        final result = await repository.getMyPrayerRequests('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.status, PrayerRequestStatus.praying);
        expect(result.dataOrNull?.single.ministryName, 'Worship Team');
      },
    );

    test(
      'maps a non-anonymous review row (with requester profile joined) '
      'into the domain entity',
      () async {
        when(() => mockDataSource.getPrayerRequestRowsForReview()).thenAnswer(
          (_) async => [
            {
              'id': 'pr1',
              'message': 'Please pray for my family.',
              'is_anonymous': false,
              'status': 'received',
              'created_at': '2026-08-01T00:00:00.000Z',
              'ministry_id': null,
              'ministries': null,
              'profiles': {'display_name': 'Jane Doe'},
              'admin_reply': null,
            },
          ],
        );

        final result = await repository.getPrayerRequestsForReview();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.requesterName, 'Jane Doe');
        expect(result.dataOrNull?.single.isAnonymous, isFalse);
      },
    );

    test(
      'maps an anonymous review row (null joined profile) to a null '
      'requesterName rather than throwing',
      () async {
        when(() => mockDataSource.getPrayerRequestRowsForReview()).thenAnswer(
          (_) async => [
            {
              'id': 'pr2',
              'message': 'Struggling lately, please pray.',
              'is_anonymous': true,
              'status': 'received',
              'created_at': '2026-08-02T00:00:00.000Z',
              'ministry_id': null,
              'ministries': null,
              'profiles': null,
              'admin_reply': null,
            },
          ],
        );

        final result = await repository.getPrayerRequestsForReview();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.requesterName, isNull);
        expect(result.dataOrNull?.single.isAnonymous, isTrue);
      },
    );

    test('updateStatus sends the status raw string to the datasource', () async {
      when(
        () => mockDataSource.updateStatus(id: 'pr1', status: 'answered'),
      ).thenAnswer((_) async {});

      final result = await repository.updateStatus(
        id: 'pr1',
        status: PrayerRequestStatus.answered,
      );

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateStatus(id: 'pr1', status: 'answered'),
      ).called(1);
    });
  });
}
