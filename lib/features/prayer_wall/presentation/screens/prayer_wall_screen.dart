import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../providers/wall_posts_provider.dart';
import '../widgets/prayer_wall_post_tile.dart';

/// The public feed — every authenticated member sees the same list,
/// mirrors `MinistriesScreen`'s `RefreshIndicator` shape but with no
/// search/category filtering (not asked for this phase).
class PrayerWallScreen extends ConsumerWidget {
  const PrayerWallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPosts = ref.watch(wallPostsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Prayer Wall',
        actions: [
          IconButton(
            tooltip: 'Post to Wall',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoutes.postToWall),
          ),
        ],
      ),
      body: asyncPosts.when(
        data: (posts) {
          if (posts.isEmpty) {
            return const _EmptyState(
              message: 'No prayer requests on the wall yet.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(wallPostsProvider.future),
            child: MaxWidthCenter(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: posts.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final PrayerWallPost post = posts[index];
                  return PrayerWallPostTile(post: post);
                },
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load the prayer wall.",
          onRetry: () => ref.invalidate(wallPostsProvider),
        ),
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
