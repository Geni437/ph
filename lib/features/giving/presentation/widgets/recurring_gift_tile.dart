import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/recurring_gift.dart';
import '../providers/recurring_gift_cancel_view_model.dart';
import '../utils/currency_formatting.dart';

class RecurringGiftTile extends ConsumerWidget {
  const RecurringGiftTile({required this.recurringGift, super.key});

  final RecurringGift recurringGift;

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel recurring gift?'),
        content: Text(
          'This stops your ${recurringGift.interval.label.toLowerCase()} '
          'gift to ${recurringGift.fundName ?? 'this fund'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel gift'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref
          .read(recurringGiftCancelViewModelProvider(recurringGift.id).notifier)
          .cancel();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isCanceling = ref.watch(
      recurringGiftCancelViewModelProvider(
        recurringGift.id,
      ).select((state) => state.isLoading),
    );

    return PremiumCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  recurringGift.fundName ?? 'Recurring Gift',
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${formatAmountCents(recurringGift.amountCents, currency: recurringGift.currency)} '
                  '· ${recurringGift.interval.label}',
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!recurringGift.isActive)
            Text(
              'Canceled',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else if (isCanceling)
            Semantics(
              label: 'Canceling',
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: () => _confirmCancel(context, ref),
              child: const Text('Cancel'),
            ),
        ],
      ),
    );
  }
}
