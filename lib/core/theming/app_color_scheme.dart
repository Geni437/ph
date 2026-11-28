import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds the light and dark [ColorScheme]s from [AppColors]. Hand-tuned
/// rather than [ColorScheme.fromSeed] so the Awaken olive/teal values come
/// through exactly, instead of a seeded scheme's derived tints.
///
/// Light is the primary scheme for the Awaken City Church rebrand — a
/// clean, ivory-surfaced look with olive-green and teal accents sampled
/// from the logo. Dark is an opt-in variant of the same family.
abstract final class AppColorScheme {
  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.gold,
    onPrimary: AppColors.onGold,
    primaryContainer: AppColors.goldTint,
    onPrimaryContainer: AppColors.goldLight,
    secondary: AppColors.navySurfaceRaised,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.navySurfaceWarm,
    onSecondaryContainer: AppColors.goldLight,
    tertiary: AppColors.goldLight,
    onTertiary: AppColors.onGold,
    tertiaryContainer: AppColors.navySurfaceWarm,
    onTertiaryContainer: AppColors.goldLight,
    error: AppColors.error,
    onError: Colors.black,
    surface: AppColors.navyBg,
    onSurface: AppColors.darkText,
    surfaceContainerLowest: Color(0xFF0A0A0F),
    surfaceContainerLow: AppColors.navyBg,
    surfaceContainer: AppColors.navySurface,
    surfaceContainerHigh: AppColors.navySurfaceRaised,
    surfaceContainerHighest: AppColors.navyBorderRaised,
    onSurfaceVariant: AppColors.darkTextSecondary,
    outline: AppColors.navyBorder,
    // Matches the handoff's near-universal card border (#1C3375) — most
    // card/tile components in this app key off `outlineVariant`, not
    // `outline`, for their border. True list-separator dividers (a
    // different, slightly lighter value, #13285F) reference
    // `AppColors.navyDivider` directly rather than this scheme slot.
    outlineVariant: AppColors.navyBorder,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Colors.white,
    onInverseSurface: AppColors.navyBg,
    inversePrimary: AppColors.navySurfaceRaised,
  );

  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.goldOnLight,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE2EACD),
    onPrimaryContainer: Color(0xFF212A09),
    secondary: AppColors.lightSurfaceRaised,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFDCE8EA),
    onSecondaryContainer: AppColors.lightSurfaceRaised,
    tertiary: AppColors.goldOnLight,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFE2EACD),
    onTertiaryContainer: Color(0xFF212A09),
    error: AppColors.lightErrorText,
    onError: Colors.white,
    surface: AppColors.lightBg,
    onSurface: AppColors.lightText,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: AppColors.lightBg,
    surfaceContainer: AppColors.lightSurface,
    surfaceContainerHigh: Color(0xFFECE7DC),
    surfaceContainerHighest: Color(0xFFE0D9C8),
    onSurfaceVariant: AppColors.lightTextSecondary,
    outline: AppColors.lightBorder,
    outlineVariant: AppColors.lightDivider,
    shadow: AppColors.lightText,
    scrim: AppColors.lightText,
    inverseSurface: AppColors.navyBg,
    onInverseSurface: Colors.white,
    inversePrimary: AppColors.gold,
  );
}
