import 'package:flutter/material.dart';

/// A toggle switch — per design-handoff/DESIGN_SPEC.md §4: 52×32 track
/// (`primary` on / `surfaceContainerHighest` off) with a 26px knob,
/// animated over 200ms. Thin wrapper over [Switch] rather than a
/// hand-rolled track/knob, since Material's own hit-testing/animation
/// already does the right thing — only the track/thumb colors and size
/// need to match the spec.
class PremiumToggle extends StatelessWidget {
  const PremiumToggle({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Transform.scale(
      scale: 0.9,
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: scheme.primary,
        activeThumbColor: scheme.onPrimary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        inactiveThumbColor: const Color(0xFFC9D3EC),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
