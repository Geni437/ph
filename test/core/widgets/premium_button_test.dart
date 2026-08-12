import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_button.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('PremiumButton', () {
    testWidgets('tapping an enabled button fires onPressed', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        wrap(PremiumButton(label: 'Continue', onPressed: () => tapped = true)),
      );

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('a null onPressed renders a disabled button that ignores taps', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const PremiumButton(label: 'Disabled', onPressed: null)),
      );

      // Should not throw even though there's nothing listening for the tap.
      await tester.tap(find.text('Disabled'));
      await tester.pump();

      expect(find.text('Disabled'), findsOneWidget);
    });

    testWidgets('isLoading shows a spinner and suppresses tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        wrap(
          PremiumButton(
            label: 'Saving',
            isLoading: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Saving'));
      await tester.pump();

      expect(tapped, isFalse);
    });
  });
}
