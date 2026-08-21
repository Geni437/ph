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
import '../../../live_calls/domain/entities/call_lifecycle_stage.dart';
import '../../../live_calls/domain/entities/group_call.dart';
import '../../../live_calls/domain/entities/group_call_participant.dart';
import '../../../live_calls/presentation/providers/group_call_detail_provider.dart';
import '../../../live_calls/presentation/providers/group_call_end_view_model.dart';
import '../../../live_calls/presentation/providers/group_call_participants_provider.dart';
import '../../../live_calls/presentation/screens/in_call_args.dart';
import '../widgets/group_call_participant_admin_tile.dart';

/// Host/admin's session-management screen — edit/end-session actions plus
/// the participant approval queue, mirroring `MinistryMembersScreen`'s
/// two-section shape (pending vs. approved) for a single fetch.
class GroupCallAdminDetailScreen extends ConsumerWidget {
  const GroupCallAdminDetailScreen({required this.groupCallId, super.key});

  final String groupCallId;

  Future<void> _confirmEndSession(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'End this session for everyone?',
      message: 'Every participant will be disconnected.',
      confirmLabel: 'End Session',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(groupCallEndViewModelProvider(groupCallId).notifier).end();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncGroupCall = ref.watch(groupCallDetailProvider(groupCallId));
    final asyncParticipants = ref.watch(groupCallParticipantsProvider(groupCallId));
    final bool isEnding = ref.watch(
      groupCallEndViewModelProvider(groupCallId).select((s) => s.isLoading),
    );

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Group Session'),
      body: asyncGroupCall.when(
        data: (groupCall) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PremiumCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(groupCall.title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          OutlinedButton(
                            onPressed: () => context.push(
                              AdminRoutes.videoCallGroupEdit(groupCallId),
                              extra: groupCall,
                            ),
                            child: const Text('Edit'),
                          ),
                          if (groupCall.stage != CallLifecycleStage.cancelled &&
                              groupCall.callEndedAt == null) ...[
                            OutlinedButton(
                              onPressed: () => context.push(
                                AdminRoutes.videoCallInProgress,
                                extra: InCallArgs(
                                  callType: 'group',
                                  callId: groupCallId,
                                  isHost: true,
                                ),
                              ),
                              child: const Text('Join as Host'),
                            ),
                            PremiumButton(
                              label: 'End Session',
                              variant: PremiumButtonVariant.tertiary,
                              isLoading: isEnding,
                              onPressed: isEnding
                                  ? null
                                  : () => _confirmEndSession(context, ref),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text('Requests to join', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                asyncParticipants.when(
                  data: (participants) {
                    final pending = participants
                        .where((p) => p.status == GroupCallParticipantStatus.pending)
                        .toList();
                    final approved = participants
                        .where((p) => p.status == GroupCallParticipantStatus.approved)
                        .toList();
                    if (pending.isEmpty && approved.isEmpty) {
                      return const Text('No participants yet.');
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (pending.isEmpty) const Text('No pending requests.'),
                        for (final p in pending) ...[
                          GroupCallParticipantAdminTile(
                            groupCallId: groupCallId,
                            participant: p,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (approved.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Approved (${approved.length})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final p in approved) ...[
                            GroupCallParticipantAdminTile(
                              groupCallId: groupCallId,
                              participant: p,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stackTrace) => const Text("Couldn't load participants."),
                ),
              ],
            ),
          ),
        ),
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
