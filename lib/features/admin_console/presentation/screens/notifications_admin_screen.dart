import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/admin_notifications_provider.dart';
import '../providers/notification_delete_view_model.dart';

/// Every notification, newest scheduled-for first — compose/schedule a
/// new broadcast, or edit/cancel one that hasn't gone out yet.
class NotificationsAdminScreen extends ConsumerWidget {
  const NotificationsAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotifications = ref.watch(adminNotificationsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Notifications',
        actions: [
          IconButton(
            tooltip: 'New Notification',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.notificationNew),
          ),
        ],
      ),
      body: asyncNotifications.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return const _EmptyState(message: 'No notifications yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: notifications.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _NotificationTile(notification: notifications[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load notifications.",
          onRetry: () => ref.invalidate(adminNotificationsProvider),
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this notification?',
      message: notification.isSent
          ? 'This removes it from every member who already received it. '
              'This cannot be undone.'
          : 'This cancels it before it goes out. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (confirmed) {
      await ref
          .read(notificationDeleteViewModelProvider(notification.id).notifier)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDeleting = ref.watch(
      notificationDeleteViewModelProvider(
        notification.id,
      ).select((state) => state.isLoading),
    );
    final List<String> tags = [
      if (notification.isSent) 'Sent' else 'Scheduled',
      switch (notification.targetRole) {
        null => 'Everyone',
        UserRole.member => 'Members',
        UserRole.admin => 'Admins',
      },
      _formatDateTime(notification.scheduledFor),
    ];

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.notificationEdit(notification.id),
        extra: notification,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  notification.title,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tags.join(' · '),
                  style: textTheme.labelSmall?.copyWith(
                    color: notification.isSent
                        ? scheme.onSurfaceVariant
                        : scheme.primary,
                  ),
                ),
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

/// Hand-rolled, same convention as `giving`'s `formatGiftDate` — this
/// codebase doesn't depend on `intl`.
String _formatDateTime(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final int hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour < 12 ? 'AM' : 'PM';
  return '${months[date.month - 1]} ${date.day} · $hour12:$minute $period';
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
