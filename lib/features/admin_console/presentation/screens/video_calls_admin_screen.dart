import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_segmented_control.dart';
import '../../../live_calls/domain/entities/admin_staff.dart';
import '../../../live_calls/domain/entities/call_lifecycle_stage.dart';
import '../../../live_calls/domain/entities/call_request.dart';
import '../../../live_calls/domain/entities/group_call.dart';
import '../../../live_calls/presentation/providers/admin_call_requests_provider.dart';
import '../../../live_calls/presentation/providers/admin_staff_provider.dart';
import '../../../live_calls/presentation/providers/call_request_decision_view_model.dart';
import '../../../live_calls/presentation/providers/group_calls_provider.dart';
import '../../../live_calls/presentation/screens/in_call_args.dart';
import '../../domain/group_call_prefill.dart';

enum _CallKind { oneOnOne, group }

const List<CallLifecycleStage> _stageTabs = [
  CallLifecycleStage.pending,
  CallLifecycleStage.upcoming,
  CallLifecycleStage.active,
  CallLifecycleStage.completed,
  CallLifecycleStage.cancelled,
];

/// One toggle (One-on-One / Group Sessions) over 5 lifecycle-stage tabs —
/// both record types share the same derived-stage lens (see
/// `CallLifecycleStage`), so one shell with an inner type toggle avoids
/// duplicating the tab chrome for what would otherwise be two near-
/// identical screens.
class VideoCallsAdminScreen extends StatefulWidget {
  const VideoCallsAdminScreen({super.key});

  @override
  State<VideoCallsAdminScreen> createState() => _VideoCallsAdminScreenState();
}

class _VideoCallsAdminScreenState extends State<VideoCallsAdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: _stageTabs.length,
    vsync: this,
  );
  _CallKind _kind = _CallKind.oneOnOne;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PremiumAppBar(title: 'Video Calls'),
      floatingActionButton: _kind == _CallKind.group
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AdminRoutes.videoCallGroupNew),
              icon: const Icon(Icons.add),
              label: const Text('New Session'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: PremiumSegmentedControl<_CallKind>(
              selected: _kind,
              onChanged: (value) => setState(() => _kind = value),
              segments: const [
                PremiumSegment(value: _CallKind.oneOnOne, label: 'One-on-One'),
                PremiumSegment(value: _CallKind.group, label: 'Group Sessions'),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [for (final stage in _stageTabs) Tab(text: _stageLabel(stage))],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                for (final stage in _stageTabs)
                  _kind == _CallKind.oneOnOne
                      ? _CallRequestsByStageTab(stage: stage)
                      : _GroupCallsByStageTab(stage: stage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallRequestsByStageTab extends ConsumerWidget {
  const _CallRequestsByStageTab({required this.stage});

  final CallLifecycleStage stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequests = ref.watch(adminCallRequestsProvider);
    return asyncRequests.when(
      data: (requests) {
        final filtered = requests.where((r) => r.stage == stage).toList();
        if (filtered.isEmpty) return const _EmptyState(message: 'Nothing here.');
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _AdminCallRequestTile(request: filtered[index]),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load requests.",
        onRetry: () => ref.invalidate(adminCallRequestsProvider),
      ),
    );
  }
}

class _GroupCallsByStageTab extends ConsumerWidget {
  const _GroupCallsByStageTab({required this.stage});

  final CallLifecycleStage stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGroupCalls = ref.watch(groupCallsProvider);
    return asyncGroupCalls.when(
      data: (sessions) {
        final filtered = sessions.where((s) => s.stage == stage).toList();
        if (filtered.isEmpty) {
          return _EmptyState(
            message: stage == CallLifecycleStage.pending
                ? 'Sessions themselves are never "pending" — pending join '
                      "requests are managed from each session's own page."
                : 'Nothing here.',
          );
        }
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: filtered.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _AdminGroupCallTile(groupCall: filtered[index]),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load sessions.",
        onRetry: () => ref.invalidate(groupCallsProvider),
      ),
    );
  }
}

class _AdminGroupCallTile extends StatelessWidget {
  const _AdminGroupCallTile({required this.groupCall});

  final GroupCall groupCall;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return PremiumCard(
      onTap: () => context.push(AdminRoutes.videoCallGroupDetail(groupCall.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(groupCall.title, style: textTheme.titleSmall)),
              Text(
                groupCall.isOpen ? 'Open' : 'Request to join',
                style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            formatShortDate(groupCall.scheduledTime),
            style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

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
          if (isPending) ...[
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: isBusy ? null : () => _convertToGroupSession(context),
              child: const Text('Convert to Group Session'),
            ),
          ],
        ],
      ),
    );
  }

  void _convertToGroupSession(BuildContext context) {
    Navigator.of(context).pop();
    unawaited(
      context.push(
        AdminRoutes.videoCallGroupNew,
        extra: GroupCallPrefill(
          title: 'Call with ${widget.request.requesterName}',
          description: widget.request.reason,
        ),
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
