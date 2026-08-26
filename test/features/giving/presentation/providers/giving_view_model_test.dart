import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_payment_service_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/giving_view_model.dart';

import '../../fakes/fake_giving_payment_service.dart';

void main() {
  group('GivingViewModel', () {
    test(
      'startOneTime transitions AsyncLoading -> AsyncData and returns '
      'the checkout',
      () async {
        final fakeService = FakeGivingPaymentService();
        final container = ProviderContainer(
          overrides: [
            givingPaymentServiceProvider.overrideWithValue(fakeService),
          ],
        );
        addTearDown(container.dispose);

        final future = container
            .read(givingViewModelProvider.notifier)
            .startOneTime(fundId: 'f1', amountCents: 1000, currency: 'usd');

        expect(
          container.read(givingViewModelProvider),
          const AsyncLoading<void>(),
        );

        final checkout = await future;

        expect(
          container.read(givingViewModelProvider),
          const AsyncData<void>(null),
        );
        expect(checkout, testCheckout);
        expect(fakeService.createOneTimeCallCount, 1);
      },
    );

    test('startOneTime transitions to AsyncError on failure', () async {
      final fakeService = FakeGivingPaymentService(
        failureToReturn: const Failure.validation(message: 'Card declined.'),
      );
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final checkout = await container
          .read(givingViewModelProvider.notifier)
          .startOneTime(fundId: 'f1', amountCents: 1000, currency: 'usd');

      final state = container.read(givingViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<ValidationFailure>());
      expect(checkout, isNull);
    });

    test('completeOneTime calls captureOneTimeCheckout', () async {
      final fakeService = FakeGivingPaymentService();
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(givingViewModelProvider.notifier)
          .completeOneTime('order-1');

      expect(container.read(givingViewModelProvider).hasError, isFalse);
      expect(fakeService.captureOneTimeCallCount, 1);
    });

    test('startRecurring calls the payment service with the interval', () async {
      final fakeService = FakeGivingPaymentService();
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final checkout = await container
          .read(givingViewModelProvider.notifier)
          .startRecurring(
            fundId: 'f1',
            amountCents: 1000,
            currency: 'usd',
            interval: GivingInterval.monthly,
          );

      expect(container.read(givingViewModelProvider).hasError, isFalse);
      expect(checkout, testCheckout);
      expect(fakeService.createRecurringCallCount, 1);
    });

    test('completeRecurring calls confirmRecurringCheckout', () async {
      final fakeService = FakeGivingPaymentService();
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(givingViewModelProvider.notifier)
          .completeRecurring('sub-1');

      expect(container.read(givingViewModelProvider).hasError, isFalse);
      expect(fakeService.confirmRecurringCallCount, 1);
    });
  });
}
