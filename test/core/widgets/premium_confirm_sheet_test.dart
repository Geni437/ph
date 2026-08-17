import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_confirm_sheet.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(ValueChanged<bool> onResult) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              final bool result = await showPremiumConfirmSheet(
                context,
                title: 'Sign Out',
                message: 'Are you sure you want to sign out?',
                confirmLabel: 'Sign Out',
                isDestructive: true,
              );
              onResult(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  group('showPremiumConfirmSheet', () {
    testWidgets('shows the title and message', (tester) async {
      await tester.pumpWidget(wrap((_) {}));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Both the sheet title and the confirm button read "Sign Out" here.
      expect(find.text('Sign Out'), findsWidgets);
      expect(find.text('Are you sure you want to sign out?'), findsOneWidget);
    });

    testWidgets('tapping the confirm action resolves true and dismisses', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(wrap((value) => result = value));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign Out').last);
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.text('Are you sure you want to sign out?'), findsNothing);
    });

    testWidgets('tapping cancel resolves false', (tester) async {
      bool? result;
      await tester.pumpWidget(wrap((value) => result = value));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });
  });
}
