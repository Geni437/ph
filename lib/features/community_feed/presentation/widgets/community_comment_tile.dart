import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/community_comment.dart';
import '../providers/comment_delete_view_model.dart';

class CommunityCommentTile extends ConsumerWidget {
  const CommunityCommentTile({required this.comment, super.key});

  final CommunityComment comment;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Delete comment?',
      message: 'This removes this comment from the thread.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(commentDeleteViewModelProvider(comment.postId, comment.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String userId = ref.watch(currentUserIdProvider);
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;
    final bool isAuthor = comment.authorId == userId;
    final bool isDeleting = ref.watch(
      commentDeleteViewModelProvider(
        comment.postId,
        comment.id,
      ).select((state) => state.isLoading),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: scheme.secondaryContainer,
            backgroundImage: comment.authorAvatarUrl != null
                ? NetworkImage(comment.authorAvatarUrl!)
                : null,
            child: comment.authorAvatarUrl == null
                ? Text(
                    comment.authorName.isEmpty
                        ? '?'
                        : comment.authorName[0].toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(comment.authorName, style: textTheme.labelLarge),
                    ),
                    Text(
                      formatShortDate(comment.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(comment.body, style: textTheme.bodyMedium),
              ],
            ),
          ),
          if (isAuthor || isAdmin)
            isDeleting
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.xs),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : IconButton(
                    tooltip: 'Delete comment',
                    icon: Icon(Icons.close, size: 18, color: scheme.error),
                    onPressed: () => _confirmDelete(context, ref),
                  ),
        ],
      ),
    );
  }
}
