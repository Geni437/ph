import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/option_card.dart';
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

    Widget choice(RsvpStatus status, IconData icon) {
      final bool selected = answer?.status == status;
      return Expanded(
        child: OptionCard(
          selected: selected,
          onTap: () => onChoose(status),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? scheme.primary : scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(status.label, style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                signedIn ? 'Will you be there?' : "Sign in to let us know you're coming",
                style: text.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  choice(RsvpStatus.going, LucideIcons.check),
                  const SizedBox(width: AppSpacing.sm),
                  choice(RsvpStatus.notGoing, LucideIcons.x),
                ],
              ),
              if (going) ...[
                const SizedBox(height: AppSpacing.sm),
                _GuestStepper(count: answer!.guestCount, onChanged: onGuests),
              ],
            ],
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
        Expanded(child: Text('Bringing guests', style: text.bodyLarge)),
        IconButton.outlined(
          tooltip: 'Remove a guest',
          onPressed: count > 0 ? () => onChanged(count - 1) : null,
          icon: const Icon(LucideIcons.minus, size: 18),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Add a guest',
          onPressed: count < maxEventGuests ? () => onChanged(count + 1) : null,
          icon: const Icon(LucideIcons.plus, size: 18),
        ),
      ],
    );
  }
}
