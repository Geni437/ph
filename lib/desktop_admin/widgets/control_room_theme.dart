import 'package:flutter/material.dart';

import '../../core/theming/app_colors.dart';

/// The control rooms (Studio, Radio) are always dark, whatever the app theme:
/// they're used in a dim booth during the service, where a bright screen glares and pictures
/// are judged against black.
ThemeData controlRoomTheme(ThemeData base) {
  final ColorScheme scheme = base.colorScheme.copyWith(
    brightness: Brightness.dark,
    surface: AppColors.studioPanel,
    onSurface: AppColors.studioInk,
    onSurfaceVariant: AppColors.studioMuted,
    surfaceContainerLowest: AppColors.studioGround,
    surfaceContainerLow: AppColors.studioPanel,
    surfaceContainer: AppColors.studioPanel,
    surfaceContainerHigh: AppColors.studioRaised,
    surfaceContainerHighest: AppColors.studioRaised,
    outline: AppColors.studioMuted,
    outlineVariant: AppColors.studioLine,
    primary: AppColors.railAccent,
    onPrimary: AppColors.studioGround,
    secondary: AppColors.studioInk,
    // Selected segments and tonal buttons: a dim lime, not the light theme's pale fill.
    secondaryContainer: const Color(0xFF34401F),
    onSecondaryContainer: AppColors.railAccent,
    error: AppColors.tallyProgram,
  );
  return base.copyWith(
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.studioGround,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.studioInk,
      displayColor: AppColors.studioInk,
    ),
    iconTheme: const IconThemeData(color: AppColors.studioMuted),
    dividerColor: AppColors.studioLine,
    inputDecorationTheme: const InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: AppColors.studioRaised,
      labelStyle: TextStyle(color: AppColors.studioMuted),
      hintStyle: TextStyle(color: AppColors.studioMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.studioLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.studioLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.railAccent, width: 1.5),
      ),
    ),
  );
}
