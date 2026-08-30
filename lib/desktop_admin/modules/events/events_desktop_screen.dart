import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_events_provider.dart';
import '../../../features/admin_console/presentation/providers/event_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/event_admin_form.dart';
import '../../../features/events/domain/entities/event.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Every event regardless of date, reusing the exact same [EventAdminForm]
/// mobile uses (dropped into a dialog instead of a full-screen push).
class EventsDesktopScreen extends ConsumerWidget {
  const EventsDesktopScreen({super.key});

  Future<void> _openForm(BuildContext context, {Event? existingEvent}) {
    return showAdminFormDialog(
      context: context,
      title: existingEvent == null ? 'New Event' : 'Edit Event',
      width: 560,
      child: EventAdminForm(
        existingEvent: existingEvent,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this event?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(eventDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEvents = ref.watch(adminEventsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Events', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add Event'),
                onPressed: () => _openForm(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncEvents.when(
              data: (events) => AdminDataTable<Event>(
                rows: events,
                rowId: (e) => e.id,
                searchableText: (e) => '${e.title} ${e.location ?? ''}',
                onRowTap: (e) => _openForm(context, existingEvent: e),
                emptyMessage: 'No events yet.',
                columns: [
                  DataTableColumnSpec<Event>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (e) => Text(e.title),
                  ),
                  DataTableColumnSpec<Event>(
                    label: 'Starts',
                    comparator: (a, b) => a.startsAt.compareTo(b.startsAt),
                    cellBuilder: (e) => Text(_formatDate(e.startsAt)),
                  ),
                  DataTableColumnSpec<Event>(
                    label: 'Location',
                    comparator: (a, b) =>
                        (a.location ?? '').compareTo(b.location ?? ''),
                    cellBuilder: (e) => Text(e.location ?? '—'),
                  ),
                  DataTableColumnSpec<Event>(
                    label: 'Category',
                    comparator: (a, b) =>
                        (a.categoryName ?? '').compareTo(b.categoryName ?? ''),
                    cellBuilder: (e) => Text(e.categoryName ?? '—'),
                  ),
                  DataTableColumnSpec<Event>(
                    label: '',
                    cellBuilder: (e) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, e.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load events.")),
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
