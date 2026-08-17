import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/staggered_fade_slide_in.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../providers/wall_posts_provider.dart';
import '../widgets/prayer_wall_post_form.dart';
import '../widgets/prayer_wall_post_tile.dart';

/// The public feed — every authenticated member sees the same list,
/// mirrors `MinistriesScreen`'s `RefreshIndicator` shape but with no
/// search/category filtering (not asked for this phase). Posting opens
/// a bottom sheet from the FAB rather than pushing a full screen — the
/// compose form is a message field and a toggle, too short to earn its
/// own page.
class PrayerWallScreen extends ConsumerWidget {
  const PrayerWallScreen({super.key});

  Future<void> _openPostSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _PostToWallSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPosts = ref.watch(wallPostsProvider);

    return PremiumScaffold(
      title: 'Prayer Wall',
      floatingActionButton: FloatingActionButton(
        tooltip: 'Post to Wall',
        onPressed: () => _openPostSheet(context),
        child: const Icon(Icons.add),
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
                  return StaggeredFadeSlideIn(
                    index: index,
                    child: PrayerWallPostTile(post: post),
                  );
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

class _PostToWallSheet extends StatelessWidget {
  const _PostToWallSheet();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.sm),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: AppRadii.xlRadius,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant,
                      borderRadius: AppRadii.pillRadius,
                    ),
                  ),
                ),
                Text(
                  'Post to Wall',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrayerWallPostForm(
                  onSubmitted: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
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
