import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../constants/app_constants.dart';

/// Fade + slide-up entrance for list/grid items, staggered by [index] so
/// content cascades in rather than popping in all at once — the one
/// piece of motion that does more than any single-widget transition to
/// make a screen feel like a native app rather than a static page.
/// Skips the animation entirely when the platform's reduce-motion
/// setting is on.
class StaggeredFadeSlideIn extends StatelessWidget {
  const StaggeredFadeSlideIn({
    required this.index,
    required this.child,
    this.stagger = const Duration(milliseconds: 40),
    super.key,
  });

  final int index;
  final Widget child;

  /// Delay between each successive index's entrance.
  final Duration stagger;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }

    return child
        .animate(delay: stagger * index)
        .fadeIn(duration: AppDurations.medium, curve: AppCurves.standard)
        .slideY(
          begin: 0.08,
          end: 0,
          duration: AppDurations.medium,
          curve: AppCurves.standard,
        );
  }
}
