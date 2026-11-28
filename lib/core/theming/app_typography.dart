import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Builds the Material 3 type scale for the Prophet Lincoln Ministries
/// redesign: Fraunces for display/reading text, Manrope for UI text, per
/// design-handoff/tokens.json §font. Replaces the prior single-family
/// Inter scale from the Awaken City Church rebrand.
///
/// Material's TextTheme slots are mapped onto the handoff's §type scale
/// as the closest fit — the handoff doesn't use Material's naming, so
/// this is a deliberate mapping, not a 1:1 transcription:
///   screenTitle(32/600) -> headlineLarge, heroTitle(24/600) -> headlineSmall,
///   sectionTitle(20/600) -> titleLarge, cardTitle(15/700) -> titleSmall,
///   body(14/500) -> bodyMedium, reading(18/500, Fraunces) -> bodyLarge,
///   meta(13/500) -> bodySmall, overline(12/800) -> labelMedium,
///   button(16/800) -> labelLarge, tabLabel(11/600-800) -> labelSmall.
abstract final class AppTypography {
  static TextTheme textTheme(Color onSurface) {
    final TextTheme base = TextTheme(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.15,
        color: onSurface,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 36,
        fontWeight: FontWeight.w600,
        height: 1.18,
        color: onSurface,
      ),
      displaySmall: GoogleFonts.fraunces(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.2,
        color: onSurface,
      ),
      // screenTitle
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.2,
        color: onSurface,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: onSurface,
      ),
      // heroTitle
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: onSurface,
      ),
      // sectionTitle
      titleLarge: GoogleFonts.fraunces(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: onSurface,
      ),
      titleMedium: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: onSurface,
      ),
      // cardTitle
      titleSmall: GoogleFonts.manrope(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: onSurface,
      ),
      // reading (default size tier; screens offering the Aa 16/18/21
      // cycle build their own TextStyle off this family/weight directly)
      bodyLarge: GoogleFonts.fraunces(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        height: 1.65,
        color: onSurface,
      ),
      // body
      bodyMedium: GoogleFonts.manrope(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: onSurface,
      ),
      // meta
      bodySmall: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: onSurface,
      ),
      // button
      labelLarge: GoogleFonts.manrope(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: onSurface,
      ),
      // overline
      labelMedium: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1, // 0.08em @ 12px
        color: onSurface,
      ),
      // tabLabel
      labelSmall: GoogleFonts.manrope(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
    );

    return base;
  }
}
