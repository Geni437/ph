import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/community_testimony.dart';
import '../providers/approve_testimony_view_model.dart';
import '../providers/delete_testimony_view_model.dart';

/// A review-queue row: poster name, the testimony itself, an Approve
/// button when pending, and a Reject/Remove button behind a confirm
/// dialog always available — mirrors `MinistryMemberTile`'s approve/
/// decline-for-pending, remove-for-approved shape.
class AdminTestimonyTile extends ConsumerWidget {
  const AdminTestimonyTile({required this.testimony, super.key});

  final CommunityTestimony testimony;

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(testimony.isApproved ? 'Remove testimony?' : 'Reject testimony?'),
        content: Text(
          testimony.isApproved
              ? 'This removes this testimony from the public feed.'
              : 'This permanently removes this pending testimony.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(testimony.isApproved ? 'Remove' : 'Reject'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref
          .read(deleteTestimonyViewModelProvider(testimony.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isApproving = ref.watch(
      approveTestimonyViewModelProvider(
        testimony.id,
      ).select((state) => state.isLoading),
    );
    final bool isRemoving = ref.watch(
      deleteTestimonyViewModelProvider(
        testimony.id,
      ).select((state) => state.isLoading),
    );
    final bool isBusy = isApproving || isRemoving;

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(testimony.posterName, style: textTheme.titleSmall),
              ),
              Text(
                formatShortDate(testimony.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (testimony.title?.isNotEmpty == true) ...[
            Text(testimony.title!, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(testimony.description, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Chip(
                label: Text(testimony.isApproved ? 'Public' : 'Pending'),
              ),
              TextButton(
                onPressed: isBusy ? null : () => _confirmRemove(context, ref),
                child: Text(testimony.isApproved ? 'Remove' : 'Reject'),
              ),
              if (!testimony.isApproved)
                PremiumButton(
                  label: 'Approve',
                  isLoading: isApproving,
                  onPressed: isBusy
                      ? null
                      : () => ref
                          .read(
                            approveTestimonyViewModelProvider(
                              testimony.id,
                            ).notifier,
                          )
                          .approve(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
