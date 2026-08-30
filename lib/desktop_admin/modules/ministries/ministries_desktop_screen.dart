import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_ministries_provider.dart';
import '../../../features/admin_console/presentation/providers/ministry_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/ministry_admin_form.dart';
import '../../../features/ministries/domain/entities/ministry.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Every ministry, reusing the exact same [MinistryAdminForm] mobile uses
/// (dropped into a dialog instead of a full-screen push). Distinct from
/// `/approvals/ministries`, the reused member-facing browse screen used
/// for membership approvals — this is the content-authoring list.
class MinistriesDesktopScreen extends ConsumerWidget {
  const MinistriesDesktopScreen({super.key});

  Future<void> _openForm(BuildContext context, {Ministry? existingMinistry}) {
    return showAdminFormDialog(
      context: context,
      title: existingMinistry == null ? 'New Ministry' : 'Edit Ministry',
      width: 560,
      child: MinistryAdminForm(
        existingMinistry: existingMinistry,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this ministry?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(ministryDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMinistries = ref.watch(adminMinistriesProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Ministries', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Ministry'),
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncMinistries.when(
              data: (ministries) => AdminDataTable<Ministry>(
                rows: ministries,
                rowId: (m) => m.id,
                searchableText: (m) => '${m.name} ${m.leaderName ?? ''}',
                onRowTap: (m) => _openForm(context, existingMinistry: m),
                emptyMessage: 'No ministries yet.',
                columns: [
                  DataTableColumnSpec<Ministry>(
                    label: 'Name',
                    comparator: (a, b) => a.name.compareTo(b.name),
                    cellBuilder: (m) => Text(m.name),
                  ),
                  DataTableColumnSpec<Ministry>(
                    label: 'Leader',
                    comparator: (a, b) =>
                        (a.leaderName ?? '').compareTo(b.leaderName ?? ''),
                    cellBuilder: (m) => Text(m.leaderName ?? '—'),
                  ),
                  DataTableColumnSpec<Ministry>(
                    label: 'Category',
                    comparator: (a, b) =>
                        (a.categoryName ?? '').compareTo(b.categoryName ?? ''),
                    cellBuilder: (m) => Text(m.categoryName ?? '—'),
                  ),
                  DataTableColumnSpec<Ministry>(
                    label: 'Meets',
                    comparator: (a, b) => (a.meetingSchedule ?? '').compareTo(
                      b.meetingSchedule ?? '',
                    ),
                    cellBuilder: (m) => Text(m.meetingSchedule ?? '—'),
                  ),
                  DataTableColumnSpec<Ministry>(
                    label: '',
                    cellBuilder: (m) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, m.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load ministries.")),
            ),
          ),
        ],
      ),
    );
  }
}
