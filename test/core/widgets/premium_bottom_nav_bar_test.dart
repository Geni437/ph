import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_bottom_nav_bar.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  const items = [
    PremiumNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    PremiumNavItem(
      icon: Icons.play_circle_outline,
      activeIcon: Icons.play_circle_rounded,
      label: 'Sermons',
    ),
    PremiumNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  Widget wrap(int currentIndex, ValueChanged<int> onTap) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        bottomNavigationBar: PremiumBottomNavBar(
          items: items,
          currentIndex: currentIndex,
          onTap: onTap,
        ),
      ),
    );
  }

  group('PremiumBottomNavBar', () {
    testWidgets('renders every destination label', (tester) async {
      await tester.pumpWidget(wrap(0, (_) {}));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Sermons'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('tapping a destination reports its index', (tester) async {
      int? tappedIndex;
      await tester.pumpWidget(wrap(0, (index) => tappedIndex = index));

      await tester.tap(find.text('Profile'));
      await tester.pump();

      expect(tappedIndex, 2);
    });
  });
}
