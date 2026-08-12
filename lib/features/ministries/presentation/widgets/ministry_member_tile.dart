import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/ministry_member.dart';
import '../../domain/entities/ministry_membership.dart';
import '../providers/membership_decision_view_model.dart';

/// A leader's view of one request/member row: Approve/Decline for a
/// pending request, or Remove for an approved member.
class MinistryMemberTile extends ConsumerWidget {
  const MinistryMemberTile({
    required this.ministryId,
    required this.member,
    super.key,
  });

  final String ministryId;
  final MinistryMember member;

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove member?'),
        content: Text('This removes ${member.displayName} from this ministry.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref
          .read(
            membershipDecisionViewModelProvider(
              ministryId,
              member.userId,
            ).notifier,
          )
          .remove();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeciding = ref.watch(
      membershipDecisionViewModelProvider(
        ministryId,
        member.userId,
      ).select((state) => state.isLoading),
    );
    final notifier = ref.read(
      membershipDecisionViewModelProvider(ministryId, member.userId).notifier,
    );

    return PremiumCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: scheme.surfaceContainerHighest,
            backgroundImage: member.avatarUrl != null
                ? NetworkImage(member.avatarUrl!)
                : null,
            child: member.avatarUrl == null
                ? Text(
                    member.displayName.isNotEmpty
                        ? member.displayName[0].toUpperCase()
                        : '?',
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              member.displayName,
              style: textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isDeciding)
            Semantics(
              label: 'Saving',
              child: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (member.status == MembershipStatus.pending) ...[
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
          ] else if (member.status == MembershipStatus.approved)
            TextButton(
              onPressed: () => _confirmRemove(context, ref),
              child: const Text('Remove'),
            ),
        ],
      ),
    );
  }
}
