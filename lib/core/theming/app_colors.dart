import 'package:flutter/material.dart';

/// Raw "Awaken" palette — the single source of truth for every color used
/// across the app. Nothing outside this file should reference a raw hex
/// value; a future rebrand only ever touches this file plus
/// `AppColorScheme`. Token names (indigo*/plum600/gold*) are kept from the
/// prior "Sanctuary" palette on purpose — every call site across the app
/// references these names, not their values, so a rebrand never needs to
/// touch anything but this file. Every value below was sampled directly
/// from the Awaken City Church logo's actual pixels (the cross's green and
/// the dove's blue-gray), then adjusted in lightness only (same hue) where
/// a role needs guaranteed text contrast.
abstract final class AppColors {
  static const Color indigo900 = Color(0xFF212A09);
  static const Color indigo700 = Color(0xFF4D6119);
  static const Color indigo500 = Color(0xFF6C8826);
  static const Color indigo200 = Color(0xFFE2EACD);

  static const Color plum600 = Color(0xFF396575);

  static const Color gold500 = Color(0xFFC2DD3B);
  static const Color gold300 = Color(0xFFDAE897);

  static const Color ivory50 = Color(0xFFFAF7F2);
  static const Color ivory100 = Color(0xFFF1ECE3);

  static const Color charcoal950 = Color(0xFF121218);
  static const Color charcoal900 = Color(0xFF1B1B24);

  static const Color error500 = Color(0xFFB3403A);
  static const Color success500 = Color(0xFF5C8A63);

  /// Signature brand gradient used on primary CTAs and hero surfaces —
  /// green fading to blue-gray, echoing the logo's cross-into-dove blend.
  static const LinearGradient sanctuaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo700, plum600],
  );

  static const LinearGradient sanctuaryGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo500, plum600],
  );
}
