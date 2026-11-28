import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';

/// One row for a review/moderation queue's pending count. The Prophet
/// Lincoln Ministries redesign has no member features left with a review
/// queue (prayer requests/wall, dream journal, testimonies, ministries
/// and video calls were all out of design-handoff's scope and removed),
/// so no queue row types are defined here anymore — kept as the shared
/// row/badge shape for whichever admin screen needs one next.
class QueueRow extends StatelessWidget {
  const QueueRow({
    required this.icon,
    required this.label,
    required this.route,
    required this.countAsync,
    super.key,
  });

  final IconData icon;
  final String label;
  final String route;
  final AsyncValue<int> countAsync;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PremiumCard(
      onTap: () => context.push(route),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          countAsync.when(
            data: (count) => CountBadge(count: count),
            loading: () => const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (error, stackTrace) => const Text('—'),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (count == 0) {
      return Text(
        '0',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: scheme.onErrorContainer),
      ),
    );
  }
}
