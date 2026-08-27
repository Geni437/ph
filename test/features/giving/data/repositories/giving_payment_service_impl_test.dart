import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/error/result.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_payment_service_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockFunctionsClient extends Mock implements FunctionsClient {}

void main() {
  group('GivingPaymentServiceImpl (unconfigured — null client)', () {
    final service = GivingPaymentServiceImpl(null);

    test('giveOnce returns a network Failure', () async {
      final result = await service.giveOnce(
        fundId: 'f1',
        amountCents: 1000,
        currency: 'usd',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('giveRecurring returns a network Failure', () async {
      final result = await service.giveRecurring(
        fundId: 'f1',
        amountCents: 1000,
        currency: 'usd',
        interval: GivingInterval.monthly,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('cancelRecurringGift returns a network Failure', () async {
      final result = await service.cancelRecurringGift('r1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });
  });

  group('GivingPaymentServiceImpl (configured — mocked client)', () {
    late MockSupabaseClient mockClient;
    late MockFunctionsClient mockFunctions;
    late GivingPaymentServiceImpl service;

    setUp(() {
      mockClient = MockSupabaseClient();
      mockFunctions = MockFunctionsClient();
      when(() => mockClient.functions).thenReturn(mockFunctions);
      service = GivingPaymentServiceImpl(mockClient);
    });

    test(
      'giveOnce surfaces a Failure when create-payment-intent fails — '
      'never reaching the Stripe SDK',
      () async {
        when(
          () => mockFunctions.invoke(
            'create-payment-intent',
            body: any(named: 'body'),
          ),
        ).thenThrow(
          const FunctionsHttpException(
            status: 404,
            details: {'error': 'Unknown or inactive fund'},
          ),
        );

        final result = await service.giveOnce(
          fundId: 'bad-fund',
          amountCents: 1000,
          currency: 'usd',
        );

        expect(result.isFailure, isTrue);
        expect(result.failureOrNull, isA<ServerFailure>());
        expect(
          (result.failureOrNull! as ServerFailure).message,
          'Unknown or inactive fund',
        );
      },
    );

    test(
      'giveRecurring surfaces a Failure when create-setup-intent fails — '
      'never reaching the Stripe SDK',
      () async {
        when(
          () => mockFunctions.invoke('create-setup-intent'),
        ).thenThrow(const FunctionsHttpException(status: 401));

        final result = await service.giveRecurring(
          fundId: 'f1',
          amountCents: 1000,
          currency: 'usd',
          interval: GivingInterval.weekly,
        );

        expect(result.isFailure, isTrue);
        expect(result.failureOrNull, isA<ServerFailure>());
      },
    );

    test('cancelRecurringGift returns success on a 2xx response', () async {
      when(
        () => mockFunctions.invoke(
          'cancel-subscription',
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async =>
            const FunctionResponse(data: {'success': true}, status: 200),
      );

      final result = await service.cancelRecurringGift('r1');

      expect(result.isSuccess, isTrue);
    });

    test(
      "cancelRecurringGift surfaces the Edge Function's own error message",
      () async {
        when(
          () => mockFunctions.invoke(
            'cancel-subscription',
            body: any(named: 'body'),
          ),
        ).thenThrow(
          const FunctionsHttpException(
            status: 403,
            details: {'error': 'Forbidden'},
          ),
        );

        final result = await service.cancelRecurringGift('r1');

        expect(result.isFailure, isTrue);
        expect(
          (result.failureOrNull! as ServerFailure).message,
          'Forbidden',
        );
      },
    );
  });
}
