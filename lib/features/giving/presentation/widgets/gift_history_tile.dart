import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/gift.dart';
import '../utils/currency_formatting.dart';
import '../utils/date_formatting.dart';

class GiftHistoryTile extends StatelessWidget {
  const GiftHistoryTile({required this.gift, super.key});

  final Gift gift;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final (IconData icon, Color color, String label) = switch (gift.status) {
      GiftStatus.pending => (
        Icons.hourglass_empty,
        scheme.onSurfaceVariant,
        'Pending',
      ),
      GiftStatus.succeeded => (Icons.check_circle, scheme.primary, 'Succeeded'),
      GiftStatus.failed => (Icons.error_outline, scheme.error, 'Failed'),
      GiftStatus.refunded => (
        Icons.undo,
        scheme.onSurfaceVariant,
        'Refunded',
      ),
    };

    return PremiumCard(
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(gift.fundName ?? 'Gift', style: textTheme.titleSmall),
                Text(
                  formatGiftDate(gift.createdAt),
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatAmountCents(gift.amountCents, currency: gift.currency),
                style: textTheme.titleSmall,
              ),
              Text(label, style: textTheme.labelSmall?.copyWith(color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
