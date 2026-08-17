import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theming/app_elevation.dart';
import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';

/// One option in a [PremiumSegmentedControl].
class PremiumSegment<T> {
  const PremiumSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// An iOS-style segmented control — a pill-shaped track with a floating
/// selected-segment highlight — replacing Material's `SegmentedButton`
/// (a desktop/tablet control) for the app's handful of two/three-way
/// tab switches (e.g. Sermons vs Podcasts).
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
    final bool dark = scheme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        children: [
          for (final PremiumSegment<T> segment in segments)
            Expanded(child: _buildSegment(context, scheme, dark, segment)),
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    ColorScheme scheme,
    bool dark,
    PremiumSegment<T> segment,
  ) {
    final bool isSelected = segment.value == selected;
    final Color foreground = isSelected
        ? scheme.primary
        : scheme.onSurfaceVariant;

    return GestureDetector(
      onTap: () => onChanged(segment.value),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.standard,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected ? scheme.surface : Colors.transparent,
          borderRadius: AppRadii.pillRadius,
          boxShadow: isSelected ? AppElevation.shadowSm(dark: dark) : null,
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
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
