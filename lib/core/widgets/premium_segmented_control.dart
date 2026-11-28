import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// One option in a [PremiumSegmentedControl].
class PremiumSegment<T> {
  const PremiumSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A segmented control — per design-handoff/DESIGN_SPEC.md §4: container
/// `surface`/`border`, radius 14, 4px padding; selected segment
/// `segmentActive` fill, radius 10, 800 weight white text.
class PremiumSegmentedControl<T> extends StatelessWidget {
  const PremiumSegmentedControl({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<PremiumSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.inputRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (final PremiumSegment<T> segment in segments)
            Expanded(child: _buildSegment(context, segment)),
        ],
      ),
    );
  }

  Widget _buildSegment(BuildContext context, PremiumSegment<T> segment) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isSelected = segment.value == selected;
    final Color foreground =
        isSelected ? Colors.white : scheme.onSurfaceVariant;

    return GestureDetector(
      onTap: () => onChanged(segment.value),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.standard,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : Colors.transparent,
          borderRadius: AppRadii.thumbRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (segment.icon != null) ...[
              Icon(segment.icon, size: 18, color: foreground),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              segment.label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: foreground,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
