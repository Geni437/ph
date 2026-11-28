import 'package:flutter/material.dart';

/// A small gold label above a title — "LIVE", section tags, card kickers.
/// Per design-handoff/DESIGN_SPEC.md §4: 12/800, 0.08em letter-spacing,
/// uppercase, gold.
class OverlineText extends StatelessWidget {
  const OverlineText(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: scheme.primary,
      ),
    );
  }
}
