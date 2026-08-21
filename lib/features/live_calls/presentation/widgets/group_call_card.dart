import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/call_lifecycle_stage.dart';
import '../../domain/entities/group_call.dart';

String _stageLabel(CallLifecycleStage stage) => switch (stage) {
  CallLifecycleStage.pending => 'Pending',
  CallLifecycleStage.upcoming => 'Upcoming',
  CallLifecycleStage.active => 'Active now',
  CallLifecycleStage.completed => 'Completed',
  CallLifecycleStage.cancelled => 'Cancelled',
};

/// One row on the member's browse list — tapping goes to the detail
/// screen, which is where Join Session / Request to Join actually lives
/// (mirrors `CallRequestTile` -> `CallRequestDetailScreen`).
class GroupCallCard extends StatelessWidget {
  const GroupCallCard({required this.groupCall, super.key});

  final GroupCall groupCall;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CallLifecycleStage stage = groupCall.stage;

    return PremiumCard(
      onTap: () => context.push(AppRoutes.groupCallDetail(groupCall.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  groupCall.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _stageLabel(stage),
                  style: textTheme.labelSmall?.copyWith(color: scheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            formatShortDate(groupCall.scheduledTime),
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (groupCall.description != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              groupCall.description!,
              style: textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            groupCall.isOpen ? 'Open — join anytime' : 'Request to join',
            style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
