import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_payment_service_impl.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/presentation/widgets/recurring_gift_tile.dart';

import '../../fakes/fake_giving_payment_service.dart';
import '../../fakes/fake_giving_repository.dart';

void main() {
  Widget wrap(RecurringGift recurringGift, {FakeGivingPaymentService? paymentService}) {
    return ProviderScope(
      overrides: [
        if (paymentService != null)
          givingPaymentServiceProvider.overrideWithValue(paymentService),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: RecurringGiftTile(recurringGift: recurringGift)),
      ),
    );
  }

  testWidgets('renders the fund name, amount, and interval', (tester) async {
    await tester.pumpWidget(wrap(testRecurringGift));
    await tester.pumpAndSettle();

    expect(find.text('Tithe'), findsOneWidget);
    expect(find.textContaining('Monthly'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets(
    'confirming the dialog calls the payment service to cancel',
    (tester) async {
      final fakeService = FakeGivingPaymentService();
      await tester.pumpWidget(
        wrap(testRecurringGift, paymentService: fakeService),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel recurring gift?'), findsOneWidget);

      await tester.tap(find.text('Cancel gift'));
      await tester.pumpAndSettle();

      expect(fakeService.cancelCallCount, 1);
    },
  );

  testWidgets(
    'declining the dialog does not call the payment service',
    (tester) async {
      final fakeService = FakeGivingPaymentService();
      await tester.pumpWidget(
        wrap(testRecurringGift, paymentService: fakeService),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      expect(fakeService.cancelCallCount, 0);
    },
  );

  testWidgets(
    'shows "Canceled" with no cancel button for a canceled recurring gift',
    (tester) async {
      final canceled = testRecurringGift.copyWith(
        status: RecurringGiftStatus.canceled,
      );
      await tester.pumpWidget(wrap(canceled));
      await tester.pumpAndSettle();

      expect(find.text('Canceled'), findsOneWidget);
      expect(find.text('Cancel'), findsNothing);
    },
  );
}
