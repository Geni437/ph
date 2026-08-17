import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../church_hub/domain/entities/announcement.dart';
import '../providers/admin_announcements_provider.dart';
import '../providers/announcement_delete_view_model.dart';

/// Every announcement regardless of expiry — replaces the old generic
/// table view with a screen purpose-built for this content.
class AnnouncementsAdminScreen extends ConsumerWidget {
  const AnnouncementsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAnnouncements = ref.watch(adminAnnouncementsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Announcements',
        actions: [
          IconButton(
            tooltip: 'Add Announcement',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.announcementNew),
          ),
        ],
      ),
      body: asyncAnnouncements.when(
        data: (announcements) {
          if (announcements.isEmpty) {
            return const _EmptyState(message: 'No announcements yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: announcements.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _AnnouncementTile(announcement: announcements[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load announcements.",
          onRetry: () => ref.invalidate(adminAnnouncementsProvider),
        ),
      ),
    );
  }
}

class _AnnouncementTile extends ConsumerWidget {
  const _AnnouncementTile({required this.announcement});

  final Announcement announcement;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this announcement?',
      message:
          'This removes it from the app for every member. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(announcementDeleteViewModelProvider(announcement.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      announcementDeleteViewModelProvider(
        announcement.id,
      ).select((state) => state.isLoading),
    );
    final bool isExpired =
        announcement.expiresAt != null &&
        announcement.expiresAt!.isBefore(DateTime.now());
    final List<String> tags = [
      if (announcement.isPinned) 'Pinned',
      if (isExpired) 'Expired',
    ];

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.announcementEdit(announcement.id),
        extra: announcement,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  announcement.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    tags.join(' · '),
                    style: textTheme.labelSmall?.copyWith(
                      color: isExpired ? scheme.error : scheme.primary,
                    ),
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
