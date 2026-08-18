import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/data/datasources/giving_remote_datasource.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/fund.dart';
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

    test('getAllGifts returns a network Failure', () async {
      final result = await repository.getAllGifts();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllRecurringGifts returns a network Failure', () async {
      final result = await repository.getAllRecurringGifts();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getAllFunds returns a network Failure', () async {
      final result = await repository.getAllFunds();
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createFund returns a network Failure', () async {
      final result = await repository.createFund({'name': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('updateFund returns a network Failure', () async {
      final result = await repository.updateFund('f1', {'name': 'New'});
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('deleteFund returns a network Failure', () async {
      final result = await repository.deleteFund('f1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('getFundRaisedTotals returns a network Failure', () async {
      final result = await repository.getFundRaisedTotals();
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

    test(
      "maps a successful admin gift row, joined with the member's name",
      () async {
        when(() => mockDataSource.getAllGiftRows()).thenAnswer(
          (_) async => [
            {
              'id': 'g1',
              'amount_cents': 5000,
              'currency': 'usd',
              'status': 'succeeded',
              'created_at': '2026-01-05T00:00:00.000Z',
              'funds': {'name': 'Tithe'},
              'profiles': {'display_name': 'Jane Doe'},
            },
          ],
        );

        final result = await repository.getAllGifts();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.memberName, 'Jane Doe');
        expect(result.dataOrNull?.single.fundName, 'Tithe');
      },
    );

    test(
      'falls back to "Member" when the admin gift join is null',
      () async {
        when(() => mockDataSource.getAllGiftRows()).thenAnswer(
          (_) async => [
            {
              'id': 'g2',
              'amount_cents': 1000,
              'currency': 'usd',
              'status': 'pending',
              'created_at': '2026-01-05T00:00:00.000Z',
              'funds': null,
              'profiles': null,
            },
          ],
        );

        final result = await repository.getAllGifts();

        expect(result.dataOrNull?.single.memberName, 'Member');
      },
    );

    test(
      'maps a successful admin recurring gift row, joined with the '
      "member's name",
      () async {
        when(() => mockDataSource.getAllRecurringGiftRows()).thenAnswer(
          (_) async => [
            {
              'id': 'r1',
              'amount_cents': 2500,
              'currency': 'usd',
              'interval': 'monthly',
              'status': 'active',
              'funds': {'name': 'Missions'},
              'profiles': {'display_name': 'Jane Doe'},
            },
          ],
        );

        final result = await repository.getAllRecurringGifts();

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.single.memberName, 'Jane Doe');
        expect(result.dataOrNull?.single.fundName, 'Missions');
      },
    );

    test('maps a successful fund row into the domain entity', () async {
      when(() => mockDataSource.getAllFundRows()).thenAnswer(
        (_) async => [
          {
            'id': 'f1',
            'name': 'Building Fund',
            'description': null,
            'is_active': true,
            'sort_order': 0,
            'goal_amount_cents': 500000,
            'campaign_ends_at': '2026-12-31T00:00:00.000Z',
          },
        ],
      );

      final result = await repository.getAllFunds();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull?.single.isCampaign, isTrue);
      expect(result.dataOrNull?.single.goalAmountCents, 500000);
    });

    test('createFund forwards data to the datasource', () async {
      when(() => mockDataSource.insertFund(any())).thenAnswer((_) async {});

      final result = await repository.createFund({'name': 'New'});

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.insertFund({'name': 'New'})).called(1);
    });

    test('updateFund forwards id and data to the datasource', () async {
      when(
        () => mockDataSource.updateFundRow(any(), any()),
      ).thenAnswer((_) async {});

      final result = await repository.updateFund('f1', {'name': 'Edited'});

      expect(result.isSuccess, isTrue);
      verify(
        () => mockDataSource.updateFundRow('f1', {'name': 'Edited'}),
      ).called(1);
    });

    test('deleteFund forwards the id to the datasource', () async {
      when(() => mockDataSource.deleteFundRow(any())).thenAnswer(
        (_) async {},
      );

      final result = await repository.deleteFund('f1');

      expect(result.isSuccess, isTrue);
      verify(() => mockDataSource.deleteFundRow('f1')).called(1);
    });

    test('getFundRaisedTotals maps rows into a fund id -> cents map', () async {
      when(() => mockDataSource.getFundRaisedTotalsRows()).thenAnswer(
        (_) async => [
          {'fund_id': 'f1', 'raised_cents': 102000},
          {'fund_id': 'f2', 'raised_cents': 13400},
        ],
      );

      final result = await repository.getFundRaisedTotals();

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, {'f1': 102000, 'f2': 13400});
    });
  });
}
