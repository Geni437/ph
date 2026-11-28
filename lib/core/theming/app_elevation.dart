import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Nearly-flat shadow presets, per the 2026-08-17 design-token handoff:
/// "1px hairline border + a faint 6px blur on elevated cards" — cards
/// should read as almost flat, not the app's prior soft-warm drop-shadow
/// look. The hairline border itself is applied at each call site (e.g.
/// `PremiumCard`) via `scheme.outlineVariant`, since a [BoxShadow] list
/// alone can't express a border.
abstract final class AppElevation {
  static List<BoxShadow> shadowSm({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.03),
      blurRadius: 6,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> shadowMd({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.04),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowLg({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.06),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static Color _shadowColor(bool dark) =>
      dark ? Colors.black : AppColors.lightText;
}
