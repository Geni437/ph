import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the light and dark [ColorScheme]s from [AppColors]. Hand-tuned
/// rather than [ColorScheme.fromSeed] so the light-neutral background +
/// single indigo/violet accent from the 2026-08-17 design-token handoff
/// comes through exactly, instead of a seeded scheme's derived tints.
abstract final class AppColorScheme {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.accent,
    onPrimary: Colors.white,
    primaryContainer: AppColors.accent100,
    onPrimaryContainer: AppColors.accent700,
    secondary: AppColors.accent700,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.accent100,
    onSecondaryContainer: AppColors.accent700,
    tertiary: AppColors.accent300,
    onTertiary: AppColors.accent700,
    tertiaryContainer: AppColors.accent200,
    onTertiaryContainer: AppColors.accent700,
    error: AppColors.error,
    onError: Colors.white,
    surface: AppColors.bg,
    onSurface: AppColors.text,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: AppColors.bg,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.neutral100,
    surfaceContainerHighest: AppColors.neutral200,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.outline,
    outlineVariant: AppColors.divider,
    shadow: AppColors.text,
    scrim: AppColors.text,
    inverseSurface: AppColors.charcoal900,
    onInverseSurface: Colors.white,
    inversePrimary: AppColors.accent200,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    // A lighter accent tint than light mode's `accent` — pops against the
    // near-black surface and keeps light/dark from sharing one flat hue.
    primary: AppColors.accent300,
    onPrimary: AppColors.charcoal950,
    primaryContainer: AppColors.accent700,
    onPrimaryContainer: AppColors.accent100,
    secondary: AppColors.accent300,
    onSecondary: AppColors.charcoal950,
    secondaryContainer: AppColors.charcoal800,
    onSecondaryContainer: AppColors.accent100,
    tertiary: AppColors.accent200,
    onTertiary: AppColors.charcoal950,
    tertiaryContainer: AppColors.accent700,
    onTertiaryContainer: AppColors.accent200,
    error: AppColors.errorDark,
    onError: AppColors.charcoal950,
    surface: AppColors.charcoal950,
    onSurface: Color(0xFFF3F2FA),
    surfaceContainerLowest: Color(0xFF0A0A0F),
    surfaceContainerLow: AppColors.charcoal950,
    surfaceContainer: AppColors.charcoal900,
    surfaceContainerHigh: AppColors.charcoal850,
    surfaceContainerHighest: AppColors.charcoal800,
    onSurfaceVariant: Color(0xFFC4BFCE),
    outline: Color(0xFF5A5568),
    outlineVariant: Color(0xFF35323F),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Colors.white,
    onInverseSurface: AppColors.text,
    inversePrimary: AppColors.accent700,
  );
}
