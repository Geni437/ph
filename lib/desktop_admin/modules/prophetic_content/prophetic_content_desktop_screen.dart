import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/presentation/providers/admin_prophetic_content_provider.dart';
import '../../../features/admin_console/presentation/providers/daily_content_delete_view_model.dart';
import '../../../features/admin_console/presentation/providers/prayer_focus_delete_view_model.dart';
import '../../../features/admin_console/presentation/widgets/daily_content_admin_form.dart';
import '../../../features/admin_console/presentation/widgets/prayer_focus_admin_form.dart';
import '../../../features/church_hub/domain/entities/daily_content.dart';
import '../../../features/church_hub/domain/entities/prayer_focus.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_form_dialog.dart';

/// Daily verses/declarations and weekly prayer focuses — two tabs, same
/// split as mobile's `PropheticContentAdminScreen`, each reusing its
/// exact same form widget in a dialog instead of a full-screen push.
class PropheticContentDesktopScreen extends StatelessWidget {
  const PropheticContentDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Daily Verses & Declarations'),
              Tab(text: 'Weekly Prayer Focus'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [_DailyContentTab(), _PrayerFocusTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyContentTab extends ConsumerWidget {
  const _DailyContentTab();

  Future<void> _openForm(
    BuildContext context, {
    DailyContent? existingContent,
  }) {
    return showAdminFormDialog(
      context: context,
      title: existingContent == null ? 'New Daily Content' : 'Edit Daily Content',
      child: DailyContentAdminForm(
        existingContent: existingContent,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this entry?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(dailyContentDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncContent = ref.watch(adminDailyContentProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Entry'),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncContent.when(
              data: (entries) => AdminDataTable<DailyContent>(
                rows: entries,
                rowId: (e) => e.id,
                searchableText: (e) => e.body,
                onRowTap: (e) => _openForm(context, existingContent: e),
                emptyMessage: 'No daily content yet.',
                columns: [
                  DataTableColumnSpec<DailyContent>(
                    label: 'Date',
                    comparator: (a, b) => a.contentDate.compareTo(b.contentDate),
                    cellBuilder: (e) => Text(_formatDate(e.contentDate)),
                  ),
                  DataTableColumnSpec<DailyContent>(
                    label: 'Kind',
                    comparator: (a, b) => a.kind.name.compareTo(b.kind.name),
                    cellBuilder: (e) => Text(
                      e.kind == DailyContentKind.verse ? 'Verse' : 'Declaration',
                    ),
                  ),
                  DataTableColumnSpec<DailyContent>(
                    label: 'Body',
                    cellBuilder: (e) => Text(
                      e.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DataTableColumnSpec<DailyContent>(
                    label: 'Reference',
                    cellBuilder: (e) => Text(e.reference ?? '—'),
                  ),
                  DataTableColumnSpec<DailyContent>(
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
                  const Center(child: Text("Couldn't load daily content.")),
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

class _PrayerFocusTab extends ConsumerWidget {
  const _PrayerFocusTab();

  Future<void> _openForm(BuildContext context, {PrayerFocus? existingFocus}) {
    return showAdminFormDialog(
      context: context,
      title: existingFocus == null ? 'New Prayer Focus' : 'Edit Prayer Focus',
      child: PrayerFocusAdminForm(
        existingFocus: existingFocus,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this prayer focus?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(prayerFocusDeleteViewModelProvider(id).notifier).delete();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncFocuses = ref.watch(adminPrayerFocusProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add Prayer Focus'),
              onPressed: () => _openForm(context),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncFocuses.when(
              data: (focuses) => AdminDataTable<PrayerFocus>(
                rows: focuses,
                rowId: (f) => f.id,
                searchableText: (f) => f.title,
                onRowTap: (f) => _openForm(context, existingFocus: f),
                emptyMessage: 'No prayer focuses yet.',
                columns: [
                  DataTableColumnSpec<PrayerFocus>(
                    label: 'Week Of',
                    comparator: (a, b) => a.weekStart.compareTo(b.weekStart),
                    cellBuilder: (f) => Text(_formatDate(f.weekStart)),
                  ),
                  DataTableColumnSpec<PrayerFocus>(
                    label: 'Title',
                    comparator: (a, b) => a.title.compareTo(b.title),
                    cellBuilder: (f) => Text(f.title),
                  ),
                  DataTableColumnSpec<PrayerFocus>(
                    label: '',
                    cellBuilder: (f) => IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: () => _delete(context, ref, f.id),
                    ),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  const Center(child: Text("Couldn't load prayer focuses.")),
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
