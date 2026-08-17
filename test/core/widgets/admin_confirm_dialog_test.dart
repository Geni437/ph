import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/admin_confirm_dialog.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(WidgetBuilder builder) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: Center(child: Builder(builder: builder))),
    );
  }

  group('showAdminConfirmDialog', () {
    testWidgets('returns true when the confirm button is tapped', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(
        wrap(
          (context) => ElevatedButton(
            onPressed: () async {
              result = await showAdminConfirmDialog(
                context,
                title: 'Delete this sermon?',
                message: 'This cannot be undone.',
                confirmLabel: 'Delete',
                isDestructive: true,
              );
            },
            child: const Text('Open'),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this sermon?'), findsOneWidget);
      expect(find.text('This cannot be undone.'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('returns false when cancelled', (tester) async {
      bool? result;
      await tester.pumpWidget(
        wrap(
          (context) => ElevatedButton(
            onPressed: () async {
              result = await showAdminConfirmDialog(
                context,
                title: 'Unpublish this event?',
                message: 'Members will no longer see it.',
              );
            },
            child: const Text('Open'),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });
  });
}
