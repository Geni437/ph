import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_announcements_provider.dart';
import '../../../features/admin_console/presentation/providers/announcement_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/announcement_admin_form.dart';
import '../../../features/church_hub/domain/entities/announcement.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Every announcement regardless of expiry, reusing the exact same
/// [AnnouncementAdminForm] mobile uses (dropped into a dialog instead of
/// a full-screen push).
class AnnouncementsDesktopScreen extends ConsumerWidget {
  const AnnouncementsDesktopScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    Announcement? existingAnnouncement,
  }) {
    return showAdminFormDialog(
      context: context,
      title: existingAnnouncement == null
          ? 'New Announcement'
          : 'Edit Announcement',
      width: 560,
      child: AnnouncementAdminForm(
        existingAnnouncement: existingAnnouncement,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this announcement?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(announcementDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAnnouncements = ref.watch(adminAnnouncementsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Announcements',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Announcement'),
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncAnnouncements.when(
              data: (announcements) => AdminDataTable<Announcement>(
                rows: announcements,
                rowId: (a) => a.id,
                searchableText: (a) => a.title,
                onRowTap: (a) => _openForm(context, existingAnnouncement: a),
                emptyMessage: 'No announcements yet.',
                columns: [
                  DataTableColumnSpec<Announcement>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (a) => Text(a.title),
                  ),
                  DataTableColumnSpec<Announcement>(
                    label: 'Published',
                    comparator: (a, b) => a.publishedAt.compareTo(b.publishedAt),
                    cellBuilder: (a) => Text(_formatDate(a.publishedAt)),
                  ),
                  DataTableColumnSpec<Announcement>(
                    label: 'Expires',
                    comparator: (a, b) => (a.expiresAt ?? DateTime(9999))
                        .compareTo(b.expiresAt ?? DateTime(9999)),
                    cellBuilder: (a) => Text(
                      a.expiresAt == null ? 'Never' : _formatDate(a.expiresAt!),
                    ),
                  ),
                  DataTableColumnSpec<Announcement>(
                    label: 'Pinned',
                    comparator: (a, b) =>
                        (a.isPinned ? 1 : 0).compareTo(b.isPinned ? 1 : 0),
                    cellBuilder: (a) => Icon(
                      a.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                      size: 18,
                    ),
                  ),
                  DataTableColumnSpec<Announcement>(
                    label: '',
                    cellBuilder: (a) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, a.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load announcements.")),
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
