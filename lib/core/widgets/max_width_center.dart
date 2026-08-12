import 'package:flutter/material.dart';

/// Centers [child] and caps its width once the viewport exceeds
/// [maxWidth]. A lighter-weight responsiveness treatment than a full
/// multi-column layout — appropriate for read-like, single-column content
/// (a scrolling list of cards) that would otherwise stretch edge-to-edge
/// on a tablet/desktop-width viewport.
class MaxWidthCenter extends StatelessWidget {
  const MaxWidthCenter({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
