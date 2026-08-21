import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../live_calls/domain/entities/group_call_participant.dart';
import '../../../live_calls/presentation/providers/group_call_participant_decision_view_model.dart';

/// A host/admin's view of one participant row: Approve/Decline for a
/// pending request, nothing for an already-approved one (removing an
/// approved participant isn't a Phase 2 requirement — mirrors the scope
/// cut already made for group-call host controls).
class GroupCallParticipantAdminTile extends ConsumerWidget {
  const GroupCallParticipantAdminTile({
    required this.groupCallId,
    required this.participant,
    super.key,
  });

  final String groupCallId;
  final GroupCallParticipant participant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeciding = ref.watch(
      groupCallParticipantDecisionViewModelProvider(
        groupCallId,
        participant.userId,
      ).select((state) => state.isLoading),
    );
    final notifier = ref.read(
      groupCallParticipantDecisionViewModelProvider(
        groupCallId,
        participant.userId,
      ).notifier,
    );

    return PremiumCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: scheme.surfaceContainerHighest,
            backgroundImage: participant.avatarUrl != null
                ? NetworkImage(participant.avatarUrl!)
                : null,
            child: participant.avatarUrl == null
                ? Text(
                    participant.displayName.isNotEmpty
                        ? participant.displayName[0].toUpperCase()
                        : '?',
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              participant.displayName,
              style: textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isDeciding)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (participant.status == GroupCallParticipantStatus.pending) ...[
            IconButton(
              tooltip: 'Decline',
              icon: Icon(Icons.close, color: scheme.error),
              onPressed: notifier.decline,
            ),
            IconButton(
              tooltip: 'Approve',
              icon: Icon(Icons.check, color: scheme.primary),
              onPressed: notifier.approve,
            ),
          ] else
            Text(
              participant.status == GroupCallParticipantStatus.approved
                  ? 'Approved'
                  : 'Declined',
              style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}
