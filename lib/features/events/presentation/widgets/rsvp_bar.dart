import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/church_event.dart';

/// The bottom bar on an event: Going / Can't go, and when Going, how many
/// guests the member brings. Signed out, it still shows the choices (they
/// lead to sign-in) under a short line saying so.
class RsvpBar extends StatelessWidget {
  const RsvpBar({
    required this.answer,
    required this.signedIn,
    required this.onChoose,
    required this.onGuests,
    super.key,
  });

  final MyRsvp? answer;
  final bool signedIn;
  final ValueChanged<RsvpStatus> onChoose;
  final ValueChanged<int> onGuests;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final MyRsvp? answer = this.answer;
    final bool going = answer?.status == RsvpStatus.going;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // One slim row: the question, then the two choices as pills.
              Row(
                children: [
                  Expanded(
                    child: Text(
                      signedIn ? 'Will you be there?' : "Sign in to let us know you're coming",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _ChoicePill(
                    label: RsvpStatus.going.label,
                    icon: LucideIcons.check,
                    selected: going,
                    onTap: () => onChoose(RsvpStatus.going),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  _ChoicePill(
                    label: RsvpStatus.notGoing.label,
                    icon: LucideIcons.x,
                    selected: answer?.status == RsvpStatus.notGoing,
                    onTap: () => onChoose(RsvpStatus.notGoing),
                  ),
                ],
              ),
              if (going) _GuestStepper(count: answer!.guestCount, onChanged: onGuests),
            ],
          ),
        ),
      ),
    );
  }
}

/// A compact choice: 40 high, as wide as its label, filled when chosen.
class _ChoicePill extends StatelessWidget {
  const _ChoicePill({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color ink = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.pillRadius,
          side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: selected ? scheme.primary : scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: ink, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestStepper extends StatelessWidget {
  const _GuestStepper({required this.count, required this.onChanged});

  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text('Bringing guests', style: text.bodyMedium)),
        IconButton.outlined(
          visualDensity: VisualDensity.compact,
          tooltip: 'Remove a guest',
          onPressed: count > 0 ? () => onChanged(count - 1) : null,
          icon: const Icon(LucideIcons.minus, size: 18),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        IconButton.outlined(
          visualDensity: VisualDensity.compact,
          tooltip: 'Add a guest',
          onPressed: count < maxEventGuests ? () => onChanged(count + 1) : null,
          icon: const Icon(LucideIcons.plus, size: 18),
        ),
      ],
    );
  }
}
