import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/domain/entities/app_notification.dart';
import '../../../features/admin_console/presentation/providers/admin_notifications_provider.dart';
import '../../../features/admin_console/presentation/providers/notification_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/notification_admin_form.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Every scheduled/sent in-app broadcast, reusing the exact same
/// [NotificationAdminForm] mobile uses (dropped into a dialog instead of
/// a full-screen push).
class NotificationsDesktopScreen extends ConsumerWidget {
  const NotificationsDesktopScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    AppNotification? existingNotification,
  }) {
    return showAdminFormDialog(
      context: context,
      title: existingNotification == null
          ? 'New Notification'
          : 'Edit Notification',
      child: NotificationAdminForm(
        existingNotification: existingNotification,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this notification?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(notificationDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNotifications = ref.watch(adminNotificationsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Notifications',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('New Notification'),
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncNotifications.when(
              data: (notifications) => AdminDataTable<AppNotification>(
                rows: notifications,
                rowId: (n) => n.id,
                searchableText: (n) => n.title,
                onRowTap: (n) => _openForm(context, existingNotification: n),
                emptyMessage: 'No notifications yet.',
                columns: [
                  DataTableColumnSpec<AppNotification>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (n) => Text(n.title),
                  ),
                  DataTableColumnSpec<AppNotification>(
                    label: 'Scheduled For',
                    comparator: (a, b) => a.scheduledFor.compareTo(b.scheduledFor),
                    cellBuilder: (n) => Text(_formatDate(n.scheduledFor)),
                  ),
                  DataTableColumnSpec<AppNotification>(
                    label: 'Audience',
                    cellBuilder: (n) => Text(n.targetRole?.name ?? 'Everyone'),
                  ),
                  DataTableColumnSpec<AppNotification>(
                    label: 'Status',
                    comparator: (a, b) =>
                        (a.isSent ? 1 : 0).compareTo(b.isSent ? 1 : 0),
                    cellBuilder: (n) => Text(n.isSent ? 'Sent' : 'Scheduled'),
                  ),
                  DataTableColumnSpec<AppNotification>(
                    label: '',
                    cellBuilder: (n) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, n.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load notifications.")),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
