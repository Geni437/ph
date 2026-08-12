import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_color_scheme.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';

void main() {
  setUpAll(() {
    // These are plain `test()`s (no widget pumped), so nothing else
    // initializes the binding google_fonts needs to resolve its fallback.
    TestWidgetsFlutterBinding.ensureInitialized();
    // Avoid runtime font-fetching over the network during tests; fall back
    // to the platform default font instead.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppTheme', () {
    test('light theme builds with the correct color scheme', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColorScheme.light.primary);
      expect(theme.scaffoldBackgroundColor, AppColorScheme.light.surface);
    });

    test('dark theme builds with the correct color scheme', () {
      final theme = AppTheme.dark;

      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColorScheme.dark.primary);
      expect(theme.scaffoldBackgroundColor, AppColorScheme.dark.surface);
    });

    test('light and dark themes use distinct primary colors', () {
      expect(AppTheme.light.colorScheme.primary, isNot(
        AppTheme.dark.colorScheme.primary,
      ));
    });
  });
}
