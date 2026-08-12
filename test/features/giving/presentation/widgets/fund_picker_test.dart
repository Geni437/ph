import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';
import 'package:kingdom_platform/features/giving/presentation/providers/giving_form_provider.dart';
import 'package:kingdom_platform/features/giving/presentation/widgets/fund_picker.dart';

import '../../fakes/fake_giving_repository.dart';

void main() {
  Widget wrap({required void Function(BuildContext) onBuilt}) {
    return ProviderScope(
      overrides: [
        givingRepositoryProvider.overrideWithValue(FakeGivingRepository()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              onBuilt(context);
              return const FundPicker();
            },
          ),
        ),
      ),
    );
  }

  testWidgets('renders one chip per fund and auto-selects the first', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(onBuilt: (_) {}));
    await tester.pumpAndSettle();

    expect(find.text(testFund.name), findsOneWidget);
    expect(find.text(testFund2.name), findsOneWidget);

    final ChoiceChip firstChip = tester.widget(
      find.widgetWithText(ChoiceChip, testFund.name),
    );
    expect(firstChip.selected, isTrue);
  });

  testWidgets('selecting a different fund updates the form state', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(wrap(onBuilt: (context) => capturedContext = context));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, testFund2.name));
    await tester.pumpAndSettle();

    final fundId = ProviderScope.containerOf(
      capturedContext,
    ).read(givingFormProvider).fundId;
    expect(fundId, testFund2.id);
  });
}
