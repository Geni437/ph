import 'package:flutter/material.dart';

/// A muted subsection label — e.g. Give's "GIVE TOWARDS" / "HOW
/// OFTEN" / "PAY WITH". Distinct from `OverlineText` (accent-colored, used
/// for card kickers like "LIVE" or "FRIDAY · 18:00") — per design-handoff/
/// DESIGN_SPEC.md's Give screen, these subsection labels are 13/800 at
/// 0.06em in `textSecondary`, not the accent color.
class SectionKicker extends StatelessWidget {
  const SectionKicker(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        fontSize: 13,
        letterSpacing: 0.8,
      ),
    );
  }
}
