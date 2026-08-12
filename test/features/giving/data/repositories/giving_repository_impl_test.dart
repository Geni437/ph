import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/data/datasources/giving_remote_datasource.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockGivingRemoteDataSource extends Mock
    implements GivingRemoteDataSource {}

void main() {
  group('GivingRepositoryImpl (unconfigured — null datasource)', () {
    final repository = GivingRepositoryImpl(null);

    test('getFunds returns a network Failure', () async {
      final result = await repository.getFunds();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getGiftHistory returns a network Failure', () async {
      final result = await repository.getGiftHistory('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getRecurringGifts returns a network Failure', () async {
      final result = await repository.getRecurringGifts('u1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('GivingRepositoryImpl (configured — mocked datasource)', () {
    late MockGivingRemoteDataSource mockDataSource;
    late GivingRepositoryImpl repository;

    setUp(() {
      mockDataSource = MockGivingRemoteDataSource();
      repository = GivingRepositoryImpl(mockDataSource);
    });

    test('maps a thrown PostgrestException to a server Failure', () async {
      when(() => mockDataSource.getFundRows()).thenThrow(
        const PostgrestException(message: 'relation does not exist'),
      );

      final result = await repository.getFunds();

      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<ServerFailure>());
    });

    test('maps a successful gift row into the domain entity', () async {
      when(() => mockDataSource.getGiftHistoryRows('u1')).thenAnswer(
        (_) async => [
          {
            'id': 'g1',
            'amount_cents': 5000,
            'currency': 'usd',
            'status': 'succeeded',
            'created_at': '2026-01-05T00:00:00.000Z',
            'fund_id': 'f1',
            'recurring_gift_id': null,
            'funds': {'name': 'Tithe'},
          },
        ],
      );

      final result = await repository.getGiftHistory('u1');

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, hasLength(1));
      expect(result.dataOrNull?.first.fundName, 'Tithe');
      expect(result.dataOrNull?.first.amountCents, 5000);
    });

    test(
      'maps a successful recurring gift row into the domain entity',
      () async {
        when(() => mockDataSource.getRecurringGiftRows('u1')).thenAnswer(
          (_) async => [
            {
              'id': 'r1',
              'amount_cents': 2500,
              'currency': 'usd',
              'interval': 'monthly',
              'status': 'active',
              'fund_id': 'f1',
              'funds': {'name': 'Tithe'},
            },
          ],
        );

        final result = await repository.getRecurringGifts('u1');

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.first.interval, GivingInterval.monthly);
        expect(result.dataOrNull?.first.status, RecurringGiftStatus.active);
      },
    );
  });
}
