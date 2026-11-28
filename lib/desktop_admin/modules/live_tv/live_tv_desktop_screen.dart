import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import '../../../features/admin_console/presentation/providers/service_time_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/live_tv_segments_section.dart';
import '../../../features/admin_console/presentation/widgets/service_time_admin_form.dart';
import '../../../features/church_hub/domain/entities/service_time.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';
import 'tv_channel_tab.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Live TV's 2 concerns as 2 tabs: the live broadcast history/control, and
/// the general Service Times list — each reusing its exact mobile
/// form/provider.
class LiveTvDesktopScreen extends StatelessWidget {
  const LiveTvDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Live Stream'),
              Tab(text: '24/7 Channel'),
              Tab(text: 'Service Times'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _LiveStreamTab(),
                TvChannelTab(),
                _ServiceTimesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveStreamTab extends StatelessWidget {
  const _LiveStreamTab();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 560, child: LiveTvSegmentsSection()),
      ),
    );
  }
}

class _ServiceTimesTab extends ConsumerWidget {
  const _ServiceTimesTab();

  Future<void> _openForm(
    BuildContext context, {
    ServiceTime? existingServiceTime,
  }) {
    return showAdminFormDialog(
      context: context,
      title: existingServiceTime == null
          ? 'New Service Time'
          : 'Edit Service Time',
      child: ServiceTimeAdminForm(
        existingServiceTime: existingServiceTime,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this service time?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(serviceTimeDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTimes = ref.watch(adminServiceTimesProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Service Time'),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncTimes.when(
              data: (times) => AdminDataTable<ServiceTime>(
                rows: times,
                rowId: (t) => t.id,
                onRowTap: (t) => _openForm(context, existingServiceTime: t),
                emptyMessage: 'No service times yet.',
                columns: [
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Day',
                    comparator: (a, b) => a.dayOfWeek.compareTo(b.dayOfWeek),
                    cellBuilder: (t) => Text(_weekdayLabels[t.dayOfWeek]),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Time',
                    comparator: (a, b) => a.startTime.compareTo(b.startTime),
                    cellBuilder: (t) => Text(t.startTime),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Label',
                    comparator: (a, b) => a.label.compareTo(b.label),
                    cellBuilder: (t) => Text(t.label),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: 'Location',
                    comparator: (a, b) =>
                        (a.location ?? '').compareTo(b.location ?? ''),
                    cellBuilder: (t) => Text(t.location ?? '—'),
                  ),
                  DataTableColumnSpec<ServiceTime>(
                    label: '',
                    cellBuilder: (t) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, t.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load service times.")),
            ),
          ),
        ],
      ),
    );
  }
}
