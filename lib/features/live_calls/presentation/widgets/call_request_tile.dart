import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/call_lifecycle_stage.dart';
import '../../domain/entities/call_request.dart';

String _formatDateTime(DateTime date) {
  final TimeOfDay time = TimeOfDay.fromDateTime(date);
  final int hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final String minute = time.minute.toString().padLeft(2, '0');
  final String period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '${formatShortDate(date)} · $hour12:$minute $period';
}

String _stageLabel(CallLifecycleStage stage) => switch (stage) {
  CallLifecycleStage.pending => 'Pending',
  CallLifecycleStage.upcoming => 'Upcoming',
  CallLifecycleStage.active => 'Active now',
  CallLifecycleStage.completed => 'Completed',
  CallLifecycleStage.cancelled => 'Cancelled',
};

Color _stageColor(ColorScheme scheme, CallLifecycleStage stage) => switch (stage) {
  CallLifecycleStage.pending => scheme.tertiary,
  CallLifecycleStage.upcoming => scheme.primary,
  CallLifecycleStage.active => scheme.primary,
  CallLifecycleStage.completed => scheme.onSurfaceVariant,
  CallLifecycleStage.cancelled => scheme.error,
};

/// One row on the member's My Calls screen — the admin dashboard uses a
/// different tile (`_AdminCallRequestTile` in `video_calls_admin_screen.dart`)
/// since its actions differ entirely.
class CallRequestTile extends StatelessWidget {
  const CallRequestTile({required this.request, super.key});

  final CallRequest request;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final CallLifecycleStage stage = request.stage;
    final DateTime displayTime = request.scheduledTime ?? request.preferredTime;

    return PremiumCard(
      onTap: () => context.push(AppRoutes.callRequestDetail(request.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.assignedAdminName ?? 'Any available admin',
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
                  color: _stageColor(scheme, stage).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _stageLabel(stage),
                  style: textTheme.labelSmall?.copyWith(
                    color: _stageColor(scheme, stage),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _formatDateTime(displayTime),
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            request.reason,
            style: textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
