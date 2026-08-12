import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/giving_form_provider.dart';
import 'package:kingdom_platform/features/giving/presentation/widgets/amount_picker.dart';

void main() {
  Widget wrap({required void Function(BuildContext) onBuilt}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              onBuilt(context);
              return const AmountPicker();
            },
          ),
        ),
      ),
    );
  }

  testWidgets('selecting a preset chip updates the form amount', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(wrap(onBuilt: (context) => capturedContext = context));
    await tester.pumpAndSettle();

    await tester.tap(find.text(r'$50.00'));
    await tester.pumpAndSettle();

    final amountCents = ProviderScope.containerOf(
      capturedContext,
    ).read(givingFormProvider).amountCents;
    expect(amountCents, 5000);
  });

  testWidgets('entering a custom amount updates the form amount', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(wrap(onBuilt: (context) => capturedContext = context));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '12.50');
    await tester.pumpAndSettle();

    final amountCents = ProviderScope.containerOf(
      capturedContext,
    ).read(givingFormProvider).amountCents;
    expect(amountCents, 1250);
  });
}
