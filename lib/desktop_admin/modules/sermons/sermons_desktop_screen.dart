import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_sermons_provider.dart';
import '../../../features/admin_console/presentation/providers/sermon_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/sermon_admin_form.dart';
import '../../../features/live_church/domain/entities/sermon.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Every sermon/podcast, reusing the exact same [SermonAdminForm] mobile
/// uses (dropped into a dialog instead of a full-screen push).
class SermonsDesktopScreen extends ConsumerWidget {
  const SermonsDesktopScreen({super.key});

  Future<void> _openForm(BuildContext context, {Sermon? existingSermon}) {
    return showAdminFormDialog(
      context: context,
      title: existingSermon == null ? 'New Sermon or Podcast' : 'Edit Sermon',
      width: 560,
      child: SermonAdminForm(
        existingSermon: existingSermon,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this sermon?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(sermonDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSermons = ref.watch(adminSermonsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Sermons & Podcasts',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Sermon'),
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncSermons.when(
              data: (sermons) => AdminDataTable<Sermon>(
                rows: sermons,
                rowId: (s) => s.id,
                searchableText: (s) => '${s.title} ${s.speaker ?? ''}',
                onRowTap: (s) => _openForm(context, existingSermon: s),
                emptyMessage: 'No sermons or podcasts yet.',
                columns: [
                  DataTableColumnSpec<Sermon>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (s) => Text(s.title),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Speaker',
                    comparator: (a, b) =>
                        (a.speaker ?? '').compareTo(b.speaker ?? ''),
                    cellBuilder: (s) => Text(s.speaker ?? '—'),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Published',
                    comparator: (a, b) => a.publishedAt.compareTo(b.publishedAt),
                    cellBuilder: (s) => Text(_formatDate(s.publishedAt)),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Type',
                    cellBuilder: (s) => Text(
                      s.hasVideo && s.hasAudio
                          ? 'Video + Audio'
                          : s.hasVideo
                          ? 'Video'
                          : s.hasAudio
                          ? 'Audio'
                          : '—',
                    ),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: 'Featured',
                    comparator: (a, b) =>
                        (a.isFeatured ? 1 : 0).compareTo(b.isFeatured ? 1 : 0),
                    cellBuilder: (s) => Icon(
                      s.isFeatured ? Icons.star : Icons.star_border,
                      size: 18,
                    ),
                  ),
                  DataTableColumnSpec<Sermon>(
                    label: '',
                    cellBuilder: (s) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, s.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load sermons.")),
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
