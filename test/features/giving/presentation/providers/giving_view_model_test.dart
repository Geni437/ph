import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_payment_service_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/giving_view_model.dart';

import '../../fakes/fake_giving_payment_service.dart';

void main() {
  group('GivingViewModel', () {
    test('giveOnce transitions AsyncLoading -> AsyncData on success', () async {
      final fakeService = FakeGivingPaymentService();
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      final future = container
          .read(givingViewModelProvider.notifier)
          .giveOnce(fundId: 'f1', amountCents: 1000, currency: 'usd');

      expect(
        container.read(givingViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;

      expect(
        container.read(givingViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeService.giveOnceCallCount, 1);
    });

    test('giveOnce transitions to AsyncError on failure', () async {
      final fakeService = FakeGivingPaymentService(
        failureToReturn: const Failure.validation(message: 'Card declined.'),
      );
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(givingViewModelProvider.notifier)
          .giveOnce(fundId: 'f1', amountCents: 1000, currency: 'usd');

      final state = container.read(givingViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<ValidationFailure>());
    });

    test('giveRecurring calls the payment service with the interval', () async {
      final fakeService = FakeGivingPaymentService();
      final container = ProviderContainer(
        overrides: [
          givingPaymentServiceProvider.overrideWithValue(fakeService),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(givingViewModelProvider.notifier)
          .giveRecurring(
            fundId: 'f1',
            amountCents: 1000,
            currency: 'usd',
            interval: GivingInterval.monthly,
          );

      expect(container.read(givingViewModelProvider).hasError, isFalse);
      expect(fakeService.giveRecurringCallCount, 1);
    });
  });
}
