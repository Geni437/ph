import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theming/app_theme.dart';

/// Layers desktop-appropriate defaults on top of [AppTheme] — denser
/// controls and a visible focus ring matter more with mouse/keyboard than
/// on touch, but every color/type token still comes from [AppTheme] so the
/// two apps never visually diverge.
abstract final class DesktopTheme {
  static ThemeData get light => _densify(AppTheme.light);

  static ThemeData get dark => _densify(AppTheme.dark);

  static ThemeData _densify(ThemeData base) {
    // The admin is an operating tool: one workhorse sans for every level
    // (the members app keeps its display serif). Sizes and colours stay
    // AppTheme's.
    final ColorScheme scheme = base.colorScheme;
    final TextTheme manrope = GoogleFonts.manropeTextTheme(base.textTheme);
    // Desktop sizes: the phone's 16/800 button label and 18pt reading text
    // read as shouting on a 1280px screen.
    final TextTheme textTheme = manrope.copyWith(
      labelLarge: manrope.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.1),
      bodyLarge: manrope.bodyLarge?.copyWith(fontSize: 15, height: 1.45),
    );
    // One button size everywhere in the admin: 40px high, as wide as its
    // label (the phone theme makes outlined/elevated buttons full width).
    // Labels use labelLarge above (buttons and chips default to it).
    const Size buttonMin = Size(64, 40);
    const EdgeInsets buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
    return base.copyWith(
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonMin, padding: buttonPadding),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMin,
          padding: buttonPadding,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: buttonMin, padding: buttonPadding),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: buttonMin, padding: buttonPadding),
      ),
      chipTheme: base.chipTheme.copyWith(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      visualDensity: VisualDensity.standard,
      // Selected segments use the olive the tabs and sidebar use, not
      // Material's default teal secondary container.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? scheme.primaryContainer : null,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
        ),
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(true),
      ),
    );
  }
}
