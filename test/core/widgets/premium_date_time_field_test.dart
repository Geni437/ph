import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_date_time_field.dart';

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

  group('PremiumDateTimeField', () {
    testWidgets('shows a placeholder when no value is set', (tester) async {
      await tester.pumpWidget(
        wrap(
          PremiumDateTimeField(
            label: 'Starts at',
            value: null,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Starts at'), findsOneWidget);
      expect(find.text('Select a date & time'), findsOneWidget);
    });

    testWidgets('formats a date-and-time value', (tester) async {
      await tester.pumpWidget(
        wrap(
          PremiumDateTimeField(
            label: 'Starts at',
            value: DateTime(2026, 3, 5, 9, 30),
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Mar 5, 2026 · 9:30 AM'), findsOneWidget);
    });

    testWidgets('formats a date-only value without a time', (tester) async {
      await tester.pumpWidget(
        wrap(
          PremiumDateTimeField(
            label: 'Week of',
            value: DateTime(2026, 3, 5),
            includeTime: false,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Mar 5, 2026'), findsOneWidget);
    });

    testWidgets('opening the date picker shows a calendar dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PremiumDateTimeField(
            label: 'Starts at',
            value: DateTime(2026, 3, 5, 9, 30),
            onChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('Mar 5, 2026 · 9:30 AM'));
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
    });
  });
}
