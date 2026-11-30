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
    return base.copyWith(
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme),
      visualDensity: VisualDensity.standard,
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(true),
      ),
    );
  }
}
