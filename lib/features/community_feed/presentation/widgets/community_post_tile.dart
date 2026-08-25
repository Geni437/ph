import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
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

/// One post in the feed: avatar, author, timestamp, body/image, and a
/// like toggle + comment-count shortcut into the thread. Delete is
/// available to the post's own author or an admin, behind a confirm
/// sheet — mirrors `PrayerWallPostTile`'s shape, extended with a true
/// like toggle (vs. one-directional reaction) and an image.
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
      onTap: () => context.push(AppRoutes.communityPostDetail(post.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _AuthorAvatar(name: post.authorName, avatarUrl: post.authorAvatarUrl),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(post.authorName, style: textTheme.titleSmall),
              ),
              Text(
                formatShortDate(post.createdAt),
                style: textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (isAuthor || isAdmin) ...[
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
          if (post.body != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(post.body!, style: textTheme.bodyMedium),
          ],
          if (post.imageUrl != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadii.mdRadius,
              child: CachedNetworkImage(
                imageUrl: post.imageUrl!,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 220,
                  color: scheme.surfaceContainerHighest,
                ),
                errorWidget: (context, url, error) => Container(
                  height: 220,
                  color: scheme.surfaceContainerHighest,
                  child: Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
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
                ),
                label: Text('${post.likeCount}'),
              ),
              const SizedBox(width: AppSpacing.md),
              TextButton.icon(
                onPressed: () => context.push(AppRoutes.communityPostDetail(post.id)),
                icon: Icon(Icons.mode_comment_outlined, color: scheme.onSurfaceVariant),
                label: Text('${post.commentCount}'),
              ),
            ],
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
