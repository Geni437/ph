import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Breakpoint-aware layout helper so every screen from Phase 2 onward gets
/// phone/tablet responsiveness without re-deriving breakpoint logic.
class ResponsiveLayoutBuilder extends StatelessWidget {
  const ResponsiveLayoutBuilder({
    required this.phone,
    this.tablet,
    this.desktop,
    super.key,
  });

  final WidgetBuilder phone;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        if (width >= AppBreakpoints.desktop && desktop != null) {
          return desktop!(context);
        }
        if (width >= AppBreakpoints.tablet && tablet != null) {
          return tablet!(context);
        }
        return phone(context);
      },
    );
  }
}
