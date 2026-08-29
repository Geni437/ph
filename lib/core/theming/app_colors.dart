import 'package:flutter/material.dart';

/// Raw palette — the single source of truth for every color used across
/// the app. Nothing outside this file should reference a raw hex value; a
/// future rebrand only ever touches this file plus `AppColorScheme`.
///
/// Replaced 2026-08-28 per client feedback ("too much purple" — switch
/// the primary color to the lighter green from the Awaken City Church
/// logo, sampled from `assets/branding/awaken_logo.png`'s bright
/// highlight tone rather than its darker olive edge). Structure
/// otherwise unchanged from the 2026-08-17 design-token handoff: a
/// light-neutral background with a single accent color, swapped from
/// indigo/violet to green. The handoff only specified light-mode
/// values — the dark-mode neutrals below keep the app's prior near-black
/// surfaces (unreviewed dark values weren't part of the handoff) with
/// the new accent swapped in.
abstract final class AppColors {
  static const Color bg = Color(0xFFFBFBFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF23242B);
  static const Color textMuted = Color(0x8C23242B); // text @ 55%
  static const Color divider = Color(0x1F23242B); // text @ 12%
  static const Color outline = Color(0x4D23242B); // text @ 30%

  /// Neutral placeholder tiles (media/skeleton fills).
  static const Color neutral100 = Color(0xFFF3F5FE);
  static const Color neutral200 = Color(0xFFE4E7F5);

  static const Color accent = Color(0xFF8BC34A);
  static const Color accent700 = Color(0xFF558B2F);
  static const Color accent300 = Color(0xFFAED581);
  static const Color accent200 = Color(0xFFDCEDC8);
  static const Color accent100 = Color(0xFFF1F8E9);

  static const Color error = Color(0xFFB3403A);
  static const Color errorDark = Color(0xFFD9756E);
  static const Color success = Color(0xFF5C8A63);

  static const Color charcoal950 = Color(0xFF121218);
  static const Color charcoal900 = Color(0xFF1B1B24);
  static const Color charcoal850 = Color(0xFF25252F);
  static const Color charcoal800 = Color(0xFF2F2F3A);

  /// Hero/CTA gradient — kept as a named pair rather than plumbing
  /// `accent`/`accent700` through every call site directly, so a future
  /// palette swap still only touches this file. Not used for buttons
  /// (the new design's primary CTA is a flat accent fill), only the
  /// occasional hero surface (auth background, `PremiumCardVariant.gradient`).
  static const LinearGradient sanctuaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, accent700],
  );

  static const LinearGradient sanctuaryGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent300, accent700],
  );
}
