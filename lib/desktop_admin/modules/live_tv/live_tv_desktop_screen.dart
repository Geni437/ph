import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import '../../../features/admin_console/presentation/providers/live_tv_program_delete_view_model.dart';
import '../../../features/admin_console/presentation/providers/service_time_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/live_stream_control_card.dart';
import '../../../features/admin_console/presentation/widgets/live_tv_program_admin_form.dart';
import '../../../features/admin_console/presentation/widgets/service_time_admin_form.dart';
import '../../../features/church_hub/domain/entities/live_tv_program.dart';
import '../../../features/church_hub/domain/entities/service_time.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

const List<String> _weekdayLabels = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

/// Live TV's 3 previously-crammed concerns as 3 tabs: the live stream
/// control singleton, the weekly program guide, and the general Service
/// Times list — each reusing its exact mobile form/provider.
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
              Tab(text: 'Program Guide'),
              Tab(text: 'Service Times'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _LiveStreamTab(),
                _ProgramGuideTab(),
                _ServiceTimesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveStreamTab extends ConsumerWidget {
  const _LiveStreamTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncStatus = ref.watch(adminLiveStreamStatusProvider);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 560,
          child: asyncStatus.when(
            data: (status) => LiveStreamControlCard(status: status),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                const Text("Couldn't load live stream status."),
          ),
        ),
      ),
    );
  }
}

class _ProgramGuideTab extends ConsumerWidget {
  const _ProgramGuideTab();

  Future<void> _openForm(BuildContext context, {LiveTvProgram? existingProgram}) {
    return showAdminFormDialog(
      context: context,
      title: existingProgram == null ? 'New Program Slot' : 'Edit Program Slot',
      child: LiveTvProgramAdminForm(
        existingProgram: existingProgram,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this program slot?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(liveTvProgramDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPrograms = ref.watch(adminLiveTvProgramsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Program Slot'),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncPrograms.when(
              data: (programs) => AdminDataTable<LiveTvProgram>(
                rows: programs,
                rowId: (p) => p.id,
                onRowTap: (p) => _openForm(context, existingProgram: p),
                emptyMessage: 'No program slots yet.',
                columns: [
                  DataTableColumnSpec<LiveTvProgram>(
                    label: 'Day',
                    comparator: (a, b) => a.dayOfWeek.compareTo(b.dayOfWeek),
                    cellBuilder: (p) => Text(_weekdayLabels[p.dayOfWeek]),
                  ),
                  DataTableColumnSpec<LiveTvProgram>(
                    label: 'Time',
                    comparator: (a, b) => a.startTime.compareTo(b.startTime),
                    cellBuilder: (p) => Text(
                      p.endTime == null
                          ? p.startTime
                          : '${p.startTime}–${p.endTime}',
                    ),
                  ),
                  DataTableColumnSpec<LiveTvProgram>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (p) => Text(p.title),
                  ),
                  DataTableColumnSpec<LiveTvProgram>(
                    label: 'Live',
                    comparator: (a, b) =>
                        (a.isLive ? 1 : 0).compareTo(b.isLive ? 1 : 0),
                    cellBuilder: (p) => Icon(
                      p.isLive ? Icons.podcasts : Icons.play_circle_outline,
                      size: 18,
                    ),
                  ),
                  DataTableColumnSpec<LiveTvProgram>(
                    label: '',
                    cellBuilder: (p) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, p.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load the program guide.")),
            ),
          ),
        ],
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
