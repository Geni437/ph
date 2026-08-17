import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Below [AppBreakpoints.tablet], [child] renders full-bleed with no
/// width constraint at all — a phone-width screen should never be
/// squeezed into a reading column. At or above the tablet breakpoint,
/// centers [child] and caps its width so a scrolling list of cards
/// doesn't stretch edge-to-edge on a tablet/desktop-width viewport.
class MaxWidthCenter extends StatelessWidget {
  const MaxWidthCenter({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < AppBreakpoints.tablet) {
      return child;
    }
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
