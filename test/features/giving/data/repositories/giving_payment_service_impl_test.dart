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

    test('createOneTimeCheckout returns a network Failure', () async {
      final result = await service.createOneTimeCheckout(
        fundId: 'f1',
        amountCents: 1000,
        currency: 'usd',
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('captureOneTimeCheckout returns a network Failure', () async {
      final result = await service.captureOneTimeCheckout('order-1');
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('createRecurringCheckout returns a network Failure', () async {
      final result = await service.createRecurringCheckout(
        fundId: 'f1',
        amountCents: 1000,
        currency: 'usd',
        interval: GivingInterval.monthly,
      );
      expect(result.failureOrNull, isA<NetworkFailure>());
    });

    test('confirmRecurringCheckout returns a network Failure', () async {
      final result = await service.confirmRecurringCheckout('sub-1');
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
      'createOneTimeCheckout returns the order id and approval url on '
      'success',
      () async {
        when(
          () => mockFunctions.invoke(
            'create-paypal-order',
            body: any(named: 'body'),
          ),
        ).thenAnswer(
          (_) async => const FunctionResponse(
            data: {'orderId': 'order-1', 'approveUrl': 'https://paypal.com/approve'},
            status: 200,
          ),
        );

        final result = await service.createOneTimeCheckout(
          fundId: 'f1',
          amountCents: 1000,
          currency: 'usd',
        );

        expect(result.isSuccess, isTrue);
        expect(result.dataOrNull?.id, 'order-1');
        expect(result.dataOrNull?.approveUrl, 'https://paypal.com/approve');
      },
    );

    test(
      'createOneTimeCheckout surfaces a Failure when create-paypal-order '
      'fails',
      () async {
        when(
          () => mockFunctions.invoke(
            'create-paypal-order',
            body: any(named: 'body'),
          ),
        ).thenThrow(
          const FunctionsHttpException(
            status: 404,
            details: {'error': 'Unknown or inactive fund'},
          ),
        );

        final result = await service.createOneTimeCheckout(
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

    test('captureOneTimeCheckout returns success on a 2xx response', () async {
      when(
        () => mockFunctions.invoke(
          'capture-paypal-order',
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async =>
            const FunctionResponse(data: {'success': true}, status: 200),
      );

      final result = await service.captureOneTimeCheckout('order-1');

      expect(result.isSuccess, isTrue);
    });

    test(
      'createRecurringCheckout surfaces a Failure when '
      'create-paypal-subscription fails',
      () async {
        when(
          () => mockFunctions.invoke(
            'create-paypal-subscription',
            body: any(named: 'body'),
          ),
        ).thenThrow(const FunctionsHttpException(status: 401));

        final result = await service.createRecurringCheckout(
          fundId: 'f1',
          amountCents: 1000,
          currency: 'usd',
          interval: GivingInterval.weekly,
        );

        expect(result.isFailure, isTrue);
        expect(result.failureOrNull, isA<ServerFailure>());
      },
    );

    test('confirmRecurringCheckout returns success on a 2xx response', () async {
      when(
        () => mockFunctions.invoke(
          'confirm-paypal-subscription',
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async =>
            const FunctionResponse(data: {'success': true}, status: 200),
      );

      final result = await service.confirmRecurringCheckout('sub-1');

      expect(result.isSuccess, isTrue);
    });

    test('cancelRecurringGift returns success on a 2xx response', () async {
      when(
        () => mockFunctions.invoke(
          'cancel-paypal-subscription',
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
            'cancel-paypal-subscription',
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
