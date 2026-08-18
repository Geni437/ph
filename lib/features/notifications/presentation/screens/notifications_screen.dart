import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notifications_provider.dart';

bool _isToday(DateTime date) {
  final DateTime now = DateTime.now();
  return date.year == now.year && date.month == now.month && date.day == now.day;
}

/// Grouped into "Today" / "Earlier", per the 2026-08-17 design-token
/// handoff — the member-facing counterpart to admin's notification
/// composer, reading the same `notifications` table with row-level
/// security already scoping visibility (see migration `00033`).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotifications = ref.watch(notificationsProvider);

    return PremiumScaffold(
      title: 'Notifications',
      body: asyncNotifications.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return const _EmptyState(message: 'Nothing new yet.');
          }

          final List<AppNotification> today = notifications
              .where((n) => _isToday(n.scheduledFor))
              .toList();
          final List<AppNotification> earlier = notifications
              .where((n) => !_isToday(n.scheduledFor))
              .toList();

          return MaxWidthCenter(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (today.isNotEmpty) ...[
                  const _SectionLabel('Today'),
                  const SizedBox(height: AppSpacing.sm),
                  for (final notification in today)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _NotificationTile(notification: notification),
                    ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (earlier.isNotEmpty) ...[
                  const _SectionLabel('Earlier'),
                  const SizedBox(height: AppSpacing.sm),
                  for (final notification in earlier)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _NotificationTile(notification: notification),
                    ),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load notifications.",
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        letterSpacing: 1,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.secondaryContainer,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.notifications_outlined,
              size: 18,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(notification.title, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(notification.body, style: textTheme.bodySmall),
              ],
            ),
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
