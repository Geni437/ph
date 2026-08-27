import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/network/supabase_client_provider.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/giving/domain/entities/recurring_gift.dart';
import 'package:kingdom_platform/features/giving/presentation/widgets/recurring_gift_tile.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../fakes/fake_giving_repository.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockFunctionsClient extends Mock implements FunctionsClient {}

void main() {
  Widget wrap(RecurringGift recurringGift, {SupabaseClient? client}) {
    return ProviderScope(
      overrides: [
        if (client != null) supabaseClientProvider.overrideWithValue(client),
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
    'confirming the dialog invokes cancel-google-subscription',
    (tester) async {
      final mockClient = MockSupabaseClient();
      final mockFunctions = MockFunctionsClient();
      when(() => mockClient.functions).thenReturn(mockFunctions);
      when(
        () => mockFunctions.invoke(
          'cancel-google-subscription',
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async =>
            const FunctionResponse(data: {'success': true}, status: 200),
      );

      await tester.pumpWidget(wrap(testRecurringGift, client: mockClient));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel recurring gift?'), findsOneWidget);

      await tester.tap(find.text('Cancel gift'));
      await tester.pumpAndSettle();

      verify(
        () => mockFunctions.invoke(
          'cancel-google-subscription',
          body: {'recurringGiftId': testRecurringGift.id},
        ),
      ).called(1);
    },
  );

  testWidgets(
    'declining the dialog does not invoke cancel-google-subscription',
    (tester) async {
      final mockClient = MockSupabaseClient();
      final mockFunctions = MockFunctionsClient();
      when(() => mockClient.functions).thenReturn(mockFunctions);

      await tester.pumpWidget(wrap(testRecurringGift, client: mockClient));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();

      verifyNever(
        () => mockFunctions.invoke(
          'cancel-google-subscription',
          body: any(named: 'body'),
        ),
      );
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
