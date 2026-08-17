import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/church_settings_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/admin_settings_screen.dart';

import '../../fakes/fake_church_settings_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('shows Church Info and lists every taxonomy table', (
    tester,
  ) async {
    // The Church Info form above the taxonomy list is tall enough that
    // scrolling to reveal it proved flaky (its own text fields'
    // internal Scrollables confuse scrollUntilVisible) — growing the
    // test surface so the whole screen fits without scrolling is more
    // reliable here.
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          churchSettingsRepositoryProvider.overrideWithValue(
            FakeChurchSettingsRepository(),
          ),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const AdminSettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Church Info'), findsOneWidget);
    expect(find.text('Taxonomy'), findsOneWidget);
    expect(find.text('Sermon Categories'), findsOneWidget);
    expect(find.text('Event Categories'), findsOneWidget);
    expect(find.text('Ministry Categories'), findsOneWidget);
    expect(find.text('Dream Tags'), findsOneWidget);
    expect(find.text('Growth Habits'), findsOneWidget);
  });
}
