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
/// expanded), collapsed to the two tiers this app's screens actually
/// branch on.
abstract final class AppBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;
}
