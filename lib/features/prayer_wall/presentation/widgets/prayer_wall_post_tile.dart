import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../providers/my_reaction_provider.dart';
import '../providers/reaction_view_model.dart';
import '../providers/wall_post_moderation_view_model.dart';

/// One post on the public wall: poster name or "Anonymous", message,
/// a one-directional "Praying" reaction button, and — for an admin
/// only — a delete action behind a confirm dialog, mirroring
/// `MinistryMemberTile`'s confirm-before-remove pattern.
class PrayerWallPostTile extends ConsumerWidget {
  const PrayerWallPostTile({required this.post, super.key});

  final PrayerWallPost post;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Delete post?',
      message: 'This removes this post from the prayer wall.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(wallPostModerationViewModelProvider(post.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;
    final bool hasReacted =
        ref.watch(myReactionProvider(post.id)).value ?? false;
    final bool isReacting = ref.watch(
      reactionViewModelProvider(post.id).select((state) => state.isLoading),
    );
    final bool isDeleting = ref.watch(
      wallPostModerationViewModelProvider(
        post.id,
      ).select((state) => state.isLoading),
    );

    final String displayName =
        post.isAnonymous ? 'Anonymous' : (post.posterName ?? 'Member');

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PosterAvatar(name: displayName),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(displayName, style: textTheme.titleSmall),
              ),
              Text(
                formatShortDate(post.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (isAdmin) ...[
                const SizedBox(width: AppSpacing.xs),
                if (isDeleting)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    tooltip: 'Delete post',
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                    onPressed: () => _confirmDelete(context, ref),
                  ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(post.message, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          TextButton.icon(
            onPressed: (hasReacted || isReacting)
                ? null
                : () => ref
                      .read(reactionViewModelProvider(post.id).notifier)
                      .react(),
            icon: Icon(
              Icons.volunteer_activism,
              color: hasReacted ? scheme.primary : scheme.onSurfaceVariant,
            ),
            label: Text('Praying (${post.prayingCount})'),
          ),
        ],
      ),
    );
  }
}

/// Avatar-initial circle, per the 2026-08-17 design-token handoff —
/// "Anonymous" gets a generic icon instead of fabricating initials for
/// a name that doesn't exist.
class _PosterAvatar extends StatelessWidget {
  const _PosterAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isAnonymous = name == 'Anonymous';

    return CircleAvatar(
      radius: 14,
      backgroundColor: scheme.secondaryContainer,
      child: isAnonymous
          ? Icon(
              Icons.person_off_outlined,
              size: 14,
              color: scheme.onSecondaryContainer,
            )
          : Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
    );
  }
}
