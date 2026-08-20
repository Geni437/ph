import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../live_calls/domain/entities/admin_staff.dart';
import '../../../live_calls/domain/entities/call_lifecycle_stage.dart';
import '../../../live_calls/domain/entities/call_request.dart';
import '../../../live_calls/presentation/providers/admin_call_requests_provider.dart';
import '../../../live_calls/presentation/providers/admin_staff_provider.dart';
import '../../../live_calls/presentation/providers/call_request_decision_view_model.dart';
import '../../../live_calls/presentation/screens/in_call_args.dart';

/// Phase 1's minimal admin surface — one flat list (pending first),
/// approve/decline/reschedule/assign all reachable per row. The full
/// tabbed (Pending/Upcoming/Active/Completed/Cancelled × 1-on-1/Group)
/// dashboard is a later phase; this proves the decision flow end-to-end
/// first.
class VideoCallsAdminScreen extends ConsumerWidget {
  const VideoCallsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequests = ref.watch(adminCallRequestsProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Video Calls'),
      body: asyncRequests.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const _EmptyState(message: 'No call requests yet.');
          }
          final sorted = [...requests]..sort(
            (a, b) => _stageSortOrder(
              a.stage,
            ).compareTo(_stageSortOrder(b.stage)),
          );
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: sorted.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _AdminCallRequestTile(request: sorted[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load requests.",
          onRetry: () => ref.invalidate(adminCallRequestsProvider),
        ),
      ),
    );
  }
}

int _stageSortOrder(CallLifecycleStage stage) => switch (stage) {
  CallLifecycleStage.pending => 0,
  CallLifecycleStage.active => 1,
  CallLifecycleStage.upcoming => 2,
  CallLifecycleStage.completed => 3,
  CallLifecycleStage.cancelled => 4,
};

String _stageLabel(CallLifecycleStage stage) => switch (stage) {
  CallLifecycleStage.pending => 'Pending',
  CallLifecycleStage.upcoming => 'Upcoming',
  CallLifecycleStage.active => 'Active now',
  CallLifecycleStage.completed => 'Completed',
  CallLifecycleStage.cancelled => 'Cancelled',
};

class _AdminCallRequestTile extends ConsumerWidget {
  const _AdminCallRequestTile({required this.request});

  final CallRequest request;

  Future<void> _openReview(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _CallRequestReviewSheet(request: request),
    );
  }

  Future<void> _confirmDecline(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Decline this request?',
      message: '${request.requesterName} will see this request as declined.',
      confirmLabel: 'Decline',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(callRequestDecisionViewModelProvider(request.id).notifier).decline();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeciding = ref.watch(
      callRequestDecisionViewModelProvider(request.id).select((s) => s.isLoading),
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(request.requesterName, style: textTheme.titleSmall),
              ),
              Text(
                _stageLabel(request.stage),
                style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            request.reason,
            style: textTheme.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (request.assignedAdminName != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Assigned to ${request.assignedAdminName}',
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (isDeciding)
            const Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (request.status == CallRequestStatus.pending) ...[
                  TextButton(
                    onPressed: () => _confirmDecline(context, ref),
                    child: const Text('Decline'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => _openReview(context, ref),
                    child: const Text('Review & Approve'),
                  ),
                ] else if (request.status == CallRequestStatus.approved &&
                    request.callEndedAt == null) ...[
                  OutlinedButton(
                    onPressed: () => _openReview(context, ref),
                    child: const Text('Reschedule / Reassign'),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  if (request.canJoin)
                    PremiumButton(
                      label: 'Join Call',
                      onPressed: () => context.push(
                        AdminRoutes.videoCallInProgress,
                        extra: InCallArgs(callType: '1on1', callId: request.id),
                      ),
                    ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

/// One sheet for both "approve a pending request" and "reschedule/reassign
/// an already-approved one" — the fields are identical either way.
class _CallRequestReviewSheet extends ConsumerStatefulWidget {
  const _CallRequestReviewSheet({required this.request});

  final CallRequest request;

  @override
  ConsumerState<_CallRequestReviewSheet> createState() => _CallRequestReviewSheetState();
}

class _CallRequestReviewSheetState extends ConsumerState<_CallRequestReviewSheet> {
  late String? _assignedAdminId = widget.request.assignedAdminId;
  late DateTime? _scheduledTime =
      widget.request.scheduledTime ?? widget.request.preferredTime;

  @override
  Widget build(BuildContext context) {
    final bool isPending = widget.request.status == CallRequestStatus.pending;
    final List<AdminStaff> admins = ref.watch(adminStaffProvider).value ?? const [];
    final bool isBusy = ref.watch(
      callRequestDecisionViewModelProvider(widget.request.id).select((s) => s.isLoading),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPending ? 'Approve Call' : 'Reschedule / Reassign',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<String?>(
            initialValue: _assignedAdminId,
            decoration: const InputDecoration(
              labelText: 'Assign to',
              border: OutlineInputBorder(),
            ),
            items: admins
                .map(
                  (admin) => DropdownMenuItem<String?>(
                    value: admin.id,
                    child: Text(admin.displayName),
                  ),
                )
                .toList(),
            onChanged: isBusy ? null : (value) => setState(() => _assignedAdminId = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumDateTimeField(
            label: 'Scheduled date & time',
            value: _scheduledTime,
            onChanged: (value) => setState(() => _scheduledTime = value),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FilledButton(
            onPressed: isBusy ? null : () => _submit(isPending),
            child: Text(isPending ? 'Approve' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(bool isPending) async {
    final notifier = ref.read(
      callRequestDecisionViewModelProvider(widget.request.id).notifier,
    );
    if (isPending) {
      await notifier.approve(
        assignedAdminId: _assignedAdminId,
        scheduledTime: _scheduledTime,
      );
    } else {
      if (_assignedAdminId != null && _assignedAdminId != widget.request.assignedAdminId) {
        await notifier.assign(_assignedAdminId!);
      }
      if (_scheduledTime != null && _scheduledTime != widget.request.scheduledTime) {
        await notifier.reschedule(_scheduledTime!);
      }
    }
    if (mounted) Navigator.of(context).pop();
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
