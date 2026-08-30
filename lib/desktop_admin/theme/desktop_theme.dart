import 'package:flutter/material.dart';

import '../../core/theming/app_theme.dart';

/// Layers desktop-appropriate defaults on top of [AppTheme] — denser
/// controls and a visible focus ring matter more with mouse/keyboard than
/// on touch, but every color/type token still comes from [AppTheme] so the
/// two apps never visually diverge.
abstract final class DesktopTheme {
  static ThemeData get light => _densify(AppTheme.light);

  static ThemeData get dark => _densify(AppTheme.dark);

  static ThemeData _densify(ThemeData base) {
    return base.copyWith(
      visualDensity: VisualDensity.standard,
      scrollbarTheme: const ScrollbarThemeData(
        thumbVisibility: WidgetStatePropertyAll(true),
      ),
    );
  }
}
