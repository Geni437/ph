import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../live_church/domain/entities/sermon.dart';
import '../providers/admin_sermons_provider.dart';
import '../providers/sermon_delete_view_model.dart';

/// Every sermon/podcast — replaces the old generic table view with a
/// screen purpose-built for this content: title, speaker, a featured
/// star, and whether it plays as video/audio/both at a glance.
class SermonsAdminScreen extends ConsumerWidget {
  const SermonsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSermons = ref.watch(adminSermonsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Sermons & Podcasts',
        actions: [
          IconButton(
            tooltip: 'Add Sermon or Podcast',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.sermonNew),
          ),
        ],
      ),
      body: asyncSermons.when(
        data: (sermons) {
          if (sermons.isEmpty) {
            return const _EmptyState(
              message: 'No sermons or podcasts yet.',
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: sermons.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _SermonTile(sermon: sermons[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load sermons.",
          onRetry: () => ref.invalidate(adminSermonsProvider),
        ),
      ),
    );
  }
}

class _SermonTile extends ConsumerWidget {
  const _SermonTile({required this.sermon});

  final Sermon sermon;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this sermon?',
      message:
          'This removes it from the app for every member. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(sermonDeleteViewModelProvider(sermon.id).notifier).delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      sermonDeleteViewModelProvider(sermon.id).select((state) => state.isLoading),
    );
    final List<String> tags = [
      if (sermon.isFeatured) 'Featured',
      if (sermon.hasVideo) 'Video',
      if (sermon.hasAudio) 'Podcast',
    ];

    return PremiumCard(
      onTap: () =>
          context.push(AdminRoutes.sermonEdit(sermon.id), extra: sermon),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sermon.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (sermon.speaker != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    sermon.speaker!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    tags.join(' · '),
                    style: textTheme.labelSmall?.copyWith(color: scheme.primary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
        ],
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
