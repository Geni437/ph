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

/// A chat-bubble comment, WhatsApp/Messenger-style: the member's own
/// comments sit right-aligned in a filled primary bubble with no
/// avatar (mirroring how a chat app never shows your own avatar next
/// to your own messages); everyone else's sit left-aligned in a
/// neutral bubble with a small avatar. Both corners round except the
/// one nearest the sender, giving the bubble a "tail" side.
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
    final bool isMine = comment.authorId == userId;
    final bool isDeleting = ref.watch(
      commentDeleteViewModelProvider(
        comment.postId,
        comment.id,
      ).select((state) => state.isLoading),
    );

    final BorderRadius bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
      bottomLeft: Radius.circular(isMine ? 16 : 4),
      bottomRight: Radius.circular(isMine ? 4 : 16),
    );

    final bubble = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.72,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isMine ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: bubbleRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isMine)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                comment.authorName,
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
          Text(
            comment.body,
            style: textTheme.bodyMedium?.copyWith(
              color: isMine ? scheme.onPrimary : scheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            formatChatTimestamp(comment.createdAt),
            style: textTheme.labelSmall?.copyWith(
              color: isMine
                  ? scheme.onPrimary.withValues(alpha: 0.75)
                  : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMine) ...[
            _CommentAvatar(name: comment.authorName, avatarUrl: comment.authorAvatarUrl),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(child: bubble),
          if (isMine || isAdmin) ...[
            const SizedBox(width: AppSpacing.xs),
            if (isDeleting)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xs),
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _confirmDelete(context, ref),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CommentAvatar extends StatelessWidget {
  const _CommentAvatar({required this.name, this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 14,
      backgroundColor: scheme.secondaryContainer,
      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      child: avatarUrl == null
          ? Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
            )
          : null,
    );
  }
}
