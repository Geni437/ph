import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_segmented_control.dart';

enum _Tab { first, second }

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );
  }

  group('PremiumSegmentedControl', () {
    testWidgets('renders every segment label', (tester) async {
      await tester.pumpWidget(
        wrap(
          PremiumSegmentedControl<_Tab>(
            segments: const [
              PremiumSegment(value: _Tab.first, label: 'Sermons'),
              PremiumSegment(value: _Tab.second, label: 'Podcasts'),
            ],
            selected: _Tab.first,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('Sermons'), findsOneWidget);
      expect(find.text('Podcasts'), findsOneWidget);
    });

    testWidgets('tapping an unselected segment reports its value', (
      tester,
    ) async {
      _Tab? selected;

      await tester.pumpWidget(
        wrap(
          PremiumSegmentedControl<_Tab>(
            segments: const [
              PremiumSegment(value: _Tab.first, label: 'Sermons'),
              PremiumSegment(value: _Tab.second, label: 'Podcasts'),
            ],
            selected: _Tab.first,
            onChanged: (value) => selected = value,
          ),
        ),
      );

      await tester.tap(find.text('Podcasts'));
      await tester.pump();

      expect(selected, _Tab.second);
    });
  });
}
