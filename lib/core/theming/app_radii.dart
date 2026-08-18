import 'package:flutter/material.dart';

/// Corner-radius tokens, per the 2026-08-17 design-token handoff. Buttons
/// (including primary CTAs) use [md] — a deliberate reversal of the app's
/// prior pill-button convention; [pill] is kept only for chip/badge shapes
/// that still want a fully rounded track. [xl] wasn't part of the handoff
/// (only sm/md/lg were specified) — scaled down from the old scale to stay
/// proportionate to the new, tighter [lg].
abstract final class AppRadii {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;

  static const BorderRadius smRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlRadius = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}
