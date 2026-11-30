import 'package:flutter/material.dart';

/// Raw palette — the single source of truth for every color used across
/// the app. Nothing outside this file should reference a raw hex value; a
/// rebrand only ever touches this file plus `AppColorScheme`.
///
/// Restored for the Awaken City Church rebrand — light-by-default, sampled
/// from the actual Awaken logo (the cross's olive green, the dove's
/// blue-gray/teal), replacing the Prophet Lincoln Ministries dark navy/gold
/// palette. Light is the primary/default scheme; dark is a recolored
/// variant of the same olive/teal/ivory family for users who opt into it.
/// Token names are kept from the Prophet Lincoln era on purpose — every
/// call site across the app references these names, not their values, so
/// a rebrand never needs to touch anything but this file.
abstract final class AppColors {
  // --- Dark (secondary/opt-in) palette — olive/teal recolored for a dark
  // surface, not a literal "navy" hue anymore; names kept for call-site
  // stability. ---
  static const Color navyBg = Color(0xFF121218);
  static const Color navySurface = Color(0xFF1B1B24);
  static const Color navySurfaceRaised = Color(0xFF396575);
  static const Color navySurfaceWarm = Color(0xFF3A2E12);
  static const Color navySurfaceSuccess = Color(0xFF1B2F36);
  static const Color navyTabBar = Color(0xFF0E0E13);
  static const Color navyBorder = Color(0xFF34362B);
  static const Color navyBorderRaised = Color(0xFF4F7A89);
  static const Color navyDivider = Color(0xFF282A20);
  static const Color navySegmentActive = Color(0xFF4D6119);
  static const Color navySwitchOff = Color(0xFF3A3D30);

  /// The border used on secondary controls that sit *on top of* a
  /// `navySurfaceRaised` card (e.g. the Bible audio player's speed/sleep
  /// buttons, Live Service's Facebook-link/action buttons, Give's
  /// "Give again" button) — a step lighter than [navyBorder] so it reads
  /// against the raised teal, not the base dark surface.
  static const Color navyBorderOnRaised = Color(0xFF6B98A6);

  static const Color gold = Color(0xFF6C8826);
  static const Color goldLight = Color(0xFFDAE897);
  static const Color goldTint = Color(0xFF2E3A10);
  static const Color onGold = Color(0xFFFAF7F2);

  static const Color darkText = Color(0xFFFAF7F2);
  static const Color darkTextBody = Color(0xFFF1ECE3);
  static const Color darkTextSecondary = Color(0xFFC4BFCE);
  static const Color darkTextOnRaised = Color(0xFFD7E6EA);
  static const Color darkTextPlaceholder = Color(0xFF8D8A99);

  static const Color success = Color(0xFF8FC49A);
  static const Color successText = Color(0xFFD7EBDA);
  static const Color live = Color(0xFFD9756E);
  static const Color error = Color(0xFFD9756E);

  static const Color verseHighlight = Color(0x29DAE897); // goldLight @ 16%

  // --- System status (admin dashboard broadcast chain). Green "up" and amber
  // "waiting" stay distinct from the brand olive so a status never reads as
  // decoration; on-air is the broadcast tally red. ---
  static const Color statusUpLight = Color(0xFF2F7D4F);
  static const Color statusUpDark = Color(0xFF8FC49A);
  static const Color statusWaitLight = Color(0xFF9A6A12);
  static const Color statusWaitDark = Color(0xFFE3B25C);
  static const Color onAirLight = Color(0xFFB3261E);
  static const Color onAirDark = Color(0xFFE8776F);

  // --- Desktop admin sidebar: a committed deep-olive rail (the cross's green
  // taken dark), ivory ink, lime for the active marker. Dark mode drops it to
  // charcoal so the rail never glows. ---
  static const Color railOlive = Color(0xFF27310F);
  static const Color railOliveDark = Color(0xFF15170F);
  static const Color railInk = Color(0xFFF1ECE3);
  static const Color railInkMuted = Color(0xFFB9BBA6);
  static const Color railActive = Color(0x1FF1ECE3); // ivory @ 12%
  static const Color railHover = Color(0x14F1ECE3); // ivory @ 8%
  static const Color railAccent = Color(0xFFC2DD3B); // lime

  // --- Studio control room: always dark (operators work in a dim booth during
  // the service), tinted from the brand olive rather than neutral black.
  // Tally colours follow broadcast convention: red = program, green = preview.
  static const Color studioGround = Color(0xFF0F120E);
  static const Color studioPanel = Color(0xFF171B15);
  static const Color studioRaised = Color(0xFF20251C);
  static const Color studioLine = Color(0xFF2E3529);
  static const Color studioInk = Color(0xFFE9EBE3);
  static const Color studioMuted = Color(0xFF9AA190);
  static const Color tallyProgram = Color(0xFFE5484D);
  static const Color tallyPreview = Color(0xFF3DB26B);
  static const Color studioWarn = Color(0xFFE3B25C);

  // --- Light (primary/default) palette — ivory surfaces with the olive/
  // teal brand family, straight from the original Awaken rebrand. ---
  static const Color lightBg = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFF1ECE3);
  static const Color lightSurfaceRaised = Color(0xFF396575);
  static const Color lightBorder = Color(0xFFB8AFA0);
  static const Color lightDivider = Color(0xFFDCD4C4);
  static const Color lightText = Color(0xFF212A09);
  static const Color lightTextSecondary = Color(0xFF5A5568);
  static const Color goldOnLight = Color(0xFF4D6119); // olive green, 4.5:1 on white
  static const Color lightErrorText = Color(0xFFB3403A);

  /// Hero/CTA gradient — kept as a named pair rather than plumbing
  /// `goldOnLight`/`navySurfaceRaised` through every call site directly,
  /// so a future palette swap still only touches this file. Olive fading
  /// to teal, echoing the logo's cross-into-dove blend.
  static const LinearGradient sanctuaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldOnLight, navySurfaceRaised],
  );

  static const LinearGradient sanctuaryGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, navySurfaceRaised],
  );
}
