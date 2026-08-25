import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../providers/feed_posts_provider.dart';
import '../widgets/community_post_tile.dart';

class CommunityFeedScreen extends ConsumerWidget {
  const CommunityFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPosts = ref.watch(feedPostsProvider);

    return PremiumScaffold(
      title: 'Community',
      large: true,
      body: asyncPosts.when(
        data: (posts) {
          if (posts.isEmpty) {
            return const _EmptyState(message: 'No posts yet. Be the first to share.');
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(feedPostsProvider.future),
            child: MaxWidthCenter(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: posts.length,
                separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) => CommunityPostTile(post: posts[index]),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load the feed.",
          onRetry: () => ref.invalidate(feedPostsProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.communityFeedNew),
        icon: const Icon(Icons.add),
        label: const Text('Post'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
