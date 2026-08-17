import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/church_hub/presentation/screens/more_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('lists every section not covered by a bottom-nav tab', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const MoreScreen()),
    );

    expect(find.text('More'), findsOneWidget);
    expect(find.text('Giving'), findsOneWidget);
    expect(find.text('Ministries'), findsOneWidget);
    expect(find.text('Prayer Requests'), findsOneWidget);
    expect(find.text('Prayer Wall'), findsOneWidget);
    expect(find.text('Growth Tracker'), findsOneWidget);
    expect(find.text('Dream Journal'), findsOneWidget);
    expect(find.text('Testimonies'), findsOneWidget);
    expect(find.text('Bible Study'), findsOneWidget);
    // Sermons and Events have their own tabs now, so they don't belong
    // here anymore.
    expect(find.text('Sermons'), findsNothing);
    expect(find.text('Events'), findsNothing);
  });
}
