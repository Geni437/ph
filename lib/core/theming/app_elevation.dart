import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Soft, warm-tinted shadow presets. Used instead of Material's default
/// flat-with-a-hard-shadow elevation so cards read as "soft" rather than
/// "Material-default flat."
abstract final class AppElevation {
  static List<BoxShadow> shadowSm({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.04),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowMd({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.06),
      blurRadius: 16,
      spreadRadius: -2,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> shadowLg({bool dark = false}) => [
    BoxShadow(
      color: _shadowColor(dark).withValues(alpha: 0.08),
      blurRadius: 28,
      spreadRadius: -4,
      offset: const Offset(0, 12),
    ),
  ];

  static Color _shadowColor(bool dark) =>
      dark ? Colors.black : AppColors.indigo900;
}
