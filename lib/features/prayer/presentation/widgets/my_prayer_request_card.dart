import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/prayer_request.dart';
import 'prayer_common.dart';

/// One of the member's own requests: its status, who can see it, the
/// pastors' reply, and "Withdraw" while it's still pending.
class MyPrayerRequestCard extends StatelessWidget {
  const MyPrayerRequestCard({required this.request, required this.onWithdraw, super.key});

  final PrayerRequest request;
  final VoidCallback onWithdraw;

  String get _audience {
    if (!request.shareOnWall) return 'Only the pastors see this';
    final String count = request.prayedCount == 1 ? '1 prayed' : '${request.prayedCount} prayed';
    return request.isAnonymous ? 'Shared on the wall · name hidden · $count' : 'Shared on the wall · $count';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String? reply = request.adminReply;
    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PrayerStatusBadge(request.status),
              const Spacer(),
              Text(prayerTimeAgo(request.createdAt), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ExpandablePrayerText(request.message),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                request.shareOnWall ? Icons.groups_outlined : Icons.lock_outline,
                size: 15,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(_audience, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            ],
          ),
          if (reply != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: AppRadii.cardSmRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'From the pastors',
                    style: text.labelMedium?.copyWith(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(reply, style: text.bodyMedium?.copyWith(color: scheme.onPrimaryContainer, height: 1.4)),
                ],
              ),
            ),
          ],
          if (request.status == PrayerStatus.pending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onWithdraw,
                style: TextButton.styleFrom(foregroundColor: scheme.onSurfaceVariant, minimumSize: const Size(48, 48)),
                child: const Text('Withdraw'),
              ),
            ),
        ],
      ),
    );
  }
}
