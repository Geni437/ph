import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_app_bar.dart';
import 'package:kingdom_platform/core/widgets/premium_scaffold.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(Widget child) {
    return MaterialApp(theme: AppTheme.light, home: child);
  }

  group('PremiumScaffold', () {
    testWidgets('renders the title and body', (tester) async {
      await tester.pumpWidget(
        wrap(
          const PremiumScaffold(
            title: 'Sermons',
            body: Text('sermon list'),
          ),
        ),
      );

      expect(find.text('Sermons'), findsOneWidget);
      expect(find.text('sermon list'), findsOneWidget);
    });

    testWidgets('the app bar is not elevated before any scroll', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          PremiumScaffold(
            title: 'List',
            body: ListView(
              children: List.generate(
                30,
                (i) => ListTile(title: Text('Row $i')),
              ),
            ),
          ),
        ),
      );

      final PremiumAppBar bar = tester.widget(find.byType(PremiumAppBar));
      expect(bar.elevated, isFalse);
    });

    testWidgets('scrolling the body elevates the app bar', (tester) async {
      await tester.pumpWidget(
        wrap(
          PremiumScaffold(
            title: 'List',
            body: ListView(
              children: List.generate(
                30,
                (i) => ListTile(title: Text('Row $i')),
              ),
            ),
          ),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();

      final PremiumAppBar bar = tester.widget(find.byType(PremiumAppBar));
      expect(bar.elevated, isTrue);
    });
  });
}
