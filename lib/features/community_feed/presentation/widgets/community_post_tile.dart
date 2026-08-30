import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/community_post.dart';
import '../providers/my_post_like_provider.dart';
import '../providers/post_delete_view_model.dart';
import '../providers/post_like_view_model.dart';

/// One post in the feed — a social-feed card (Instagram/Facebook shape):
/// a two-line author header, an edge-to-edge photo when there is one,
/// and a like/comment action row below a hairline divider. Delete is
/// tucked into an overflow menu rather than a bare icon, available to
/// the post's own author or an admin.
class CommunityPostTile extends ConsumerWidget {
  const CommunityPostTile({required this.post, super.key});

  final CommunityPost post;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Delete post?',
      message: 'This removes this post from the community feed.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(postDeleteViewModelProvider(post.id).notifier).delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String userId = ref.watch(currentUserIdProvider);
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;
    final bool isAuthor = post.authorId == userId;
    final bool hasLiked = ref.watch(myPostLikeProvider(post.id, userId)).value ?? false;
    final bool isLiking = ref.watch(
      postLikeViewModelProvider(post.id).select((state) => state.isLoading),
    );
    final bool isDeleting = ref.watch(
      postDeleteViewModelProvider(post.id).select((state) => state.isLoading),
    );

    return PremiumCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.communityPostDetail(post.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                _AuthorAvatar(name: post.authorName, avatarUrl: post.authorAvatarUrl),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        post.authorName,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        formatChatTimestamp(post.createdAt),
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isAuthor || isAdmin)
                  isDeleting
                      ? const Padding(
                          padding: EdgeInsets.all(AppSpacing.sm),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : PopupMenuButton<void>(
                          icon: Icon(
                            Icons.more_horiz,
                            color: scheme.onSurfaceVariant,
                          ),
                          itemBuilder: (context) => [
                            PopupMenuItem<void>(
                              onTap: () => _confirmDelete(context, ref),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: scheme.error,
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    'Delete post',
                                    style: TextStyle(color: scheme.error),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
              ],
            ),
          ),
          if (post.body != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(post.body!, style: textTheme.bodyMedium),
            ),
          if (post.imageUrl != null) ...[
            SizedBox(
              height: post.body != null ? AppSpacing.sm : AppSpacing.xs,
            ),
            CachedNetworkImage(
              imageUrl: post.imageUrl!,
              width: double.infinity,
              height: 260,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 260,
                color: scheme.surfaceContainerHighest,
              ),
              errorWidget: (context, url, error) => Container(
                height: 260,
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
              ),
            ),
          ] else
            const SizedBox(height: AppSpacing.sm),
          Divider(height: 1, color: scheme.outlineVariant),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: isLiking
                      ? null
                      : () => ref
                            .read(postLikeViewModelProvider(post.id).notifier)
                            .toggle(currentlyLiked: hasLiked),
                  icon: Icon(
                        hasLiked ? Icons.favorite : Icons.favorite_outline,
                        color: hasLiked ? scheme.primary : scheme.onSurfaceVariant,
                      )
                      .animate(target: hasLiked ? 1 : 0)
                      .scaleXY(
                        begin: 1,
                        end: 1.25,
                        curve: Curves.easeOutBack,
                        duration: const Duration(milliseconds: 200),
                      )
                      .then()
                      .scaleXY(end: 1, duration: const Duration(milliseconds: 120)),
                  label: Text(
                    '${post.likeCount}',
                    style: TextStyle(
                      color: hasLiked ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.communityPostDetail(post.id)),
                  icon: Icon(Icons.mode_comment_outlined, color: scheme.onSurfaceVariant),
                  label: Text(
                    '${post.commentCount}',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({required this.name, this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 20,
      backgroundColor: scheme.secondaryContainer,
      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      child: avatarUrl == null
          ? Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer),
            )
          : null,
    );
  }
}
