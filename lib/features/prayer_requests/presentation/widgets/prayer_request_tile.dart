import 'package:flutter/material.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_request_status.dart';

/// A member's own submitted request: message, status, ministry tag if
/// any, and the admin's reply once one exists.
class PrayerRequestTile extends StatelessWidget {
  const PrayerRequestTile({required this.request, super.key});

  final PrayerRequest request;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatShortDate(request.createdAt),
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              _StatusChip(status: request.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(request.message, style: textTheme.bodyMedium),
          if (request.ministryName != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Chip(label: Text(request.ministryName!)),
          ],
          if (request.adminReply != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reply', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(request.adminReply!, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final PrayerRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final (String label, Color color) = switch (status) {
      PrayerRequestStatus.received => ('Received', scheme.onSurfaceVariant),
      PrayerRequestStatus.praying => ('Praying', scheme.primary),
      PrayerRequestStatus.answered => ('Answered', AppColors.success500),
    };
    return Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
    );
  }
}
