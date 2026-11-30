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
    final TextTheme textTheme = GoogleFonts.manropeTextTheme(base.textTheme);
    return base.copyWith(
      textTheme: textTheme,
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
