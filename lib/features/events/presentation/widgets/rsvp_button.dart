import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../domain/entities/event_rsvp.dart';
import '../providers/my_rsvp_provider.dart';
import '../providers/rsvp_view_model.dart';

/// Going/Not Going toggle for one event, revealing a guest-count stepper
/// once "Going" is selected. Every interaction saves immediately (no
/// separate confirm step), the same pattern `BookmarkButton`/
/// `DownloadButton` already use for single-tap actions.
class RsvpButton extends ConsumerWidget {
  const RsvpButton({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EventRsvp? rsvp = ref.watch(myRsvpProvider(eventId)).value;
    final bool isSaving = ref.watch(
      rsvpViewModelProvider(eventId).select((state) => state.isLoading),
    );
    final notifier = ref.read(rsvpViewModelProvider(eventId).notifier);

    final bool isGoing = rsvp?.status == RsvpStatus.going;
    final bool isNotGoing = rsvp?.status == RsvpStatus.notGoing;
    final int guestCount = rsvp?.guestCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: PremiumButton(
                label: isGoing ? "You're Going" : 'Going',
                variant: isGoing
                    ? PremiumButtonVariant.primary
                    : PremiumButtonVariant.secondary,
                isLoading: isSaving,
                onPressed: isSaving
                    ? null
                    : () => notifier.setRsvp(
                        status: RsvpStatus.going,
                        guestCount: guestCount,
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: PremiumButton(
                label: 'Not Going',
                variant: isNotGoing
                    ? PremiumButtonVariant.primary
                    : PremiumButtonVariant.tertiary,
                isLoading: isSaving,
                onPressed: isSaving
                    ? null
                    : () => notifier.setRsvp(
                        status: RsvpStatus.notGoing,
                        guestCount: 0,
                      ),
              ),
            ),
          ],
        ),
        if (isGoing) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                'Guests',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Remove a guest',
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: isSaving || guestCount <= 0
                    ? null
                    : () => notifier.setRsvp(
                        status: RsvpStatus.going,
                        guestCount: guestCount - 1,
                      ),
              ),
              Semantics(
                label: '$guestCount guests',
                child: Text(
                  '$guestCount',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Add a guest',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: isSaving
                    ? null
                    : () => notifier.setRsvp(
                        status: RsvpStatus.going,
                        guestCount: guestCount + 1,
                      ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
