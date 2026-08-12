import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the light and dark [ColorScheme]s from [AppColors]. Hand-tuned
/// rather than [ColorScheme.fromSeed] — a seeded scheme reads generic
/// "Material default"; this app's premium/spiritual tone needs deliberate
/// warm-neutral surfaces and a lime accent instead, drawn straight from
/// the Awaken City Church logo's cross and dove.
abstract final class AppColorScheme {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.indigo700,
    onPrimary: AppColors.ivory50,
    primaryContainer: AppColors.indigo200,
    onPrimaryContainer: AppColors.indigo900,
    secondary: AppColors.plum600,
    onSecondary: AppColors.ivory50,
    secondaryContainer: AppColors.ivory100,
    onSecondaryContainer: AppColors.plum600,
    tertiary: AppColors.gold500,
    onTertiary: AppColors.indigo900,
    tertiaryContainer: AppColors.gold300,
    onTertiaryContainer: AppColors.indigo900,
    error: AppColors.error500,
    onError: AppColors.ivory50,
    surface: AppColors.ivory50,
    onSurface: AppColors.indigo900,
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: AppColors.ivory50,
    surfaceContainer: AppColors.ivory100,
    surfaceContainerHigh: Color(0xFFE8E1D4),
    surfaceContainerHighest: Color(0xFFDFD6C5),
    onSurfaceVariant: Color(0xFF5A5568),
    outline: Color(0xFFB8AFA0),
    outlineVariant: Color(0xFFDCD4C4),
    shadow: AppColors.indigo900,
    scrim: AppColors.indigo900,
    inverseSurface: AppColors.charcoal900,
    onInverseSurface: AppColors.ivory50,
    inversePrimary: AppColors.indigo200,
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.indigo500,
    onPrimary: AppColors.ivory50,
    primaryContainer: AppColors.indigo700,
    onPrimaryContainer: AppColors.indigo200,
    secondary: AppColors.plum600,
    onSecondary: AppColors.ivory50,
    secondaryContainer: Color(0xFF1B2F36),
    onSecondaryContainer: AppColors.ivory100,
    tertiary: AppColors.gold300,
    onTertiary: AppColors.indigo900,
    tertiaryContainer: Color(0xFF434E0D),
    onTertiaryContainer: AppColors.gold300,
    error: Color(0xFFD9756E),
    onError: AppColors.charcoal950,
    surface: AppColors.charcoal950,
    onSurface: AppColors.ivory100,
    surfaceContainerLowest: Color(0xFF0A0A0F),
    surfaceContainerLow: AppColors.charcoal950,
    surfaceContainer: AppColors.charcoal900,
    surfaceContainerHigh: Color(0xFF25252F),
    surfaceContainerHighest: Color(0xFF2F2F3A),
    onSurfaceVariant: Color(0xFFC4BFCE),
    outline: Color(0xFF5A5568),
    outlineVariant: Color(0xFF35323F),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.ivory100,
    onInverseSurface: AppColors.indigo900,
    inversePrimary: AppColors.indigo700,
  );
}
