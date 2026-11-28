import 'package:flutter/material.dart';

/// Non-visual constants: animation timings/curves and responsive
/// breakpoints, shared across every feature so motion and layout stay
/// consistent app-wide.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

abstract final class AppCurves {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.easeOutBack;
}

/// Breakpoints follow Material 3 window-size classes (compact/medium/
/// expanded). [tablet]/[desktop] are the two tiers most screens branch
/// on via `ResponsiveLayoutBuilder`; [compact] additionally flags very
/// narrow phones (≤360dp — e.g. an iPhone SE or small Android device)
/// where even phone-tier layouts need tighter spacing/stacking.
abstract final class AppBreakpoints {
  static const double compact = 360;
  static const double tablet = 600;
  static const double desktop = 1024;
}
