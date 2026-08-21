import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../domain/entities/call_lifecycle_stage.dart';
import '../../domain/entities/group_call.dart';
import '../../domain/entities/group_call_participant.dart';
import '../providers/group_call_detail_provider.dart';
import '../providers/group_call_participation_view_model.dart';
import '../providers/my_group_participation_provider.dart';
import 'in_call_args.dart';

class GroupCallDetailScreen extends ConsumerWidget {
  const GroupCallDetailScreen({required this.groupCallId, super.key});

  final String groupCallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGroupCall = ref.watch(groupCallDetailProvider(groupCallId));

    return PremiumScaffold(
      title: 'Group Session',
      body: asyncGroupCall.when(
        data: (groupCall) => _DetailBody(groupCall: groupCall),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(groupCallDetailProvider(groupCallId)),
            child: const Text('Retry'),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.groupCall});

  final GroupCall groupCall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String userId = ref.watch(currentUserIdProvider);
    final asyncParticipation = ref.watch(
      myGroupParticipationProvider(groupCall.id, userId),
    );
    final bool isBusy = ref.watch(
      groupCallParticipationViewModelProvider(groupCall.id).select((s) => s.isLoading),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(groupCall.title, style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    formatShortDate(groupCall.scheduledTime),
                    style: textTheme.bodyMedium,
                  ),
                  if (groupCall.description != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(groupCall.description!, style: textTheme.bodyMedium),
                  ],
                  if (groupCall.maxParticipants != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Up to ${groupCall.maxParticipants} participants',
                      style: textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            asyncParticipation.when(
              data: (participation) => _ActionArea(
                groupCall: groupCall,
                participation: participation,
                isBusy: isBusy,
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionArea extends ConsumerWidget {
  const _ActionArea({
    required this.groupCall,
    required this.participation,
    required this.isBusy,
  });

  final GroupCall groupCall;
  final GroupCallParticipant? participation;
  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String userId = ref.watch(currentUserIdProvider);
    final notifier = ref.read(
      groupCallParticipationViewModelProvider(groupCall.id).notifier,
    );

    if (groupCall.stage == CallLifecycleStage.cancelled) {
      return const Text('This session was cancelled.');
    }

    if (participation == null) {
      return PremiumButton(
        label: groupCall.isOpen ? 'Join Session' : 'Request to Join',
        isLoading: isBusy,
        onPressed: isBusy ? null : () => notifier.joinOrRequest(groupCall),
      );
    }

    switch (participation!.status) {
      case GroupCallParticipantStatus.pending:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your request to join is pending approval.'),
            const SizedBox(height: AppSpacing.md),
            PremiumButton(
              label: 'Cancel Request',
              variant: PremiumButtonVariant.tertiary,
              isLoading: isBusy,
              onPressed: isBusy ? null : notifier.leave,
            ),
          ],
        );
      case GroupCallParticipantStatus.approved:
        if (!groupCall.canJoinDirectly) {
          return const Text('This session has ended.');
        }
        final bool isHost = groupCall.createdBy == userId;
        return PremiumButton(
          label: 'Join Call',
          onPressed: () => context.push(
            AppRoutes.liveCallInProgress,
            extra: InCallArgs(callType: 'group', callId: groupCall.id, isHost: isHost),
          ),
        );
      case GroupCallParticipantStatus.declined:
        return const Text('Your request to join was declined.');
      case GroupCallParticipantStatus.left:
        return PremiumButton(
          label: groupCall.isOpen ? 'Join Session' : 'Request to Join',
          isLoading: isBusy,
          onPressed: isBusy ? null : () => notifier.joinOrRequest(groupCall),
        );
    }
  }
}
