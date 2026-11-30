import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/admin_confirm_dialog.dart';
import '../../../features/admin_console/domain/catalog_table_spec.dart';
import '../../../features/admin_console/presentation/providers/catalog_delete_view_model.dart';
import '../../../features/admin_console/presentation/providers/catalog_rows_provider.dart';
import '../../../features/admin_console/presentation/widgets/admin_catalog_form.dart';
import '../../widgets/admin_bulk_action_bar.dart';
import '../../widgets/admin_data_table.dart';
import '../../widgets/admin_desktop_toast.dart';
import '../../widgets/admin_form_dialog.dart';
import '../../widgets/admin_status_chip.dart';

/// Every pure lookup table in [adminCatalogTables] in one place, reached
/// from a real top-level sidebar entry — on mobile these same 5 tables
/// are only reachable one at a time, buried inside the Church Settings
/// screen. Switching tables (left rail) resets the table's row selection,
/// since bulk actions are always scoped to one table.
class TaxonomyDesktopScreen extends ConsumerStatefulWidget {
  const TaxonomyDesktopScreen({super.key});

  @override
  ConsumerState<TaxonomyDesktopScreen> createState() => _TaxonomyDesktopScreenState();
}

class _TaxonomyDesktopScreenState extends ConsumerState<TaxonomyDesktopScreen> {
  CatalogTableSpec _activeSpec = adminCatalogTables.first;
  Set<String> _selectedIds = {};

  void _selectSpec(CatalogTableSpec spec) {
    setState(() {
      _activeSpec = spec;
      _selectedIds = {};
    });
  }

  Future<void> _openForm({Map<String, dynamic>? existingRow}) {
    return showAdminFormDialog(
      context: context,
      title: existingRow == null ? 'New ${_activeSpec.singularLabel}' : 'Edit ${_activeSpec.singularLabel}',
      child: AdminCatalogForm(
        spec: _activeSpec,
        existingRow: existingRow,
        onSaved: () => Navigator.of(context).pop(),
      ),
    );
  }

  Future<void> _deleteOne(String id) async {
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this ${_activeSpec.singularLabel.toLowerCase()}?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(catalogDeleteViewModelProvider(_activeSpec, id).notifier).delete();
  }

  Future<void> _bulkDelete() async {
    final Set<String> ids = _selectedIds;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete ${ids.length} ${_activeSpec.pluralLabel.toLowerCase()}?',
      message: 'This cannot be undone.',
      isDestructive: true,
    );
    if (!confirmed) return;
    for (final id in ids) {
      await ref.read(catalogDeleteViewModelProvider(_activeSpec, id).notifier).delete();
    }
    if (!mounted) return;
    setState(() => _selectedIds = {});
    showAdminDesktopToast(context, 'Deleted ${ids.length} rows.');
  }

  int? get _sortOrderColumn {
    final int i = _activeSpec.fields.indexWhere((f) => f.type == CatalogFieldType.sortOrder);
    return i < 0 ? null : i;
  }

  @override
  Widget build(BuildContext context) {
    final asyncRows = ref.watch(catalogRowsProvider(_activeSpec));
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String plural = _activeSpec.pluralLabel.toLowerCase();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // One chip per lookup table, only once there is more than one.
          if (adminCatalogTables.length > 1) ...[
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final spec in adminCatalogTables)
                  ChoiceChip(
                    label: Text(spec.pluralLabel),
                    selected: spec.tableKey == _activeSpec.tableKey,
                    onSelected: (_) => _selectSpec(spec),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Members browse the library by these $plural. Click a row to rename it; '
                  'the order sets how they appear in the app.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (_selectedIds.isNotEmpty)
            AdminBulkActionBar(
              selectedCount: _selectedIds.length,
              onClearSelection: () => setState(() => _selectedIds = {}),
              actions: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  onPressed: _bulkDelete,
                ),
              ],
            ),
          Expanded(
            child: asyncRows.when(
              data: (rows) => AdminDataTable<Map<String, dynamic>>(
                key: ValueKey(_activeSpec.tableKey),
                rows: rows,
                rowId: (row) => row['id'] as String,
                searchableText: (row) => row[_activeSpec.titleColumn]?.toString() ?? '',
                searchHint: 'Search $plural',
                selectable: true,
                selectedIds: _selectedIds,
                onSelectionChanged: (ids) => setState(() => _selectedIds = ids),
                onRowTap: (row) => _openForm(existingRow: row),
                emptyMessage: 'No $plural yet.',
                // Open in the order members see them: lowest sort order first.
                initialSortColumn: _sortOrderColumn,
                actions: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text('New ${_activeSpec.singularLabel.toLowerCase()}'),
                    onPressed: _openForm,
                  ),
                ],
                columns: [
                  for (final field in _activeSpec.fields)
                    DataTableColumnSpec<Map<String, dynamic>>(
                      label: field.label,
                      comparator: field.type == CatalogFieldType.sortOrder
                          ? (a, b) => ((a[field.column] as num?) ?? 0).compareTo((b[field.column] as num?) ?? 0)
                          : (a, b) => Comparable.compare(
                              (a[field.column] ?? '').toString(),
                              (b[field.column] ?? '').toString(),
                            ),
                      cellBuilder: (row) => switch (field.type) {
                        CatalogFieldType.boolean =>
                          (row[field.column] as bool? ?? false)
                              ? const StatusChip('Yes', tone: ChipTone.good)
                              : const StatusChip('No'),
                        CatalogFieldType.sortOrder => NumberCell(row[field.column]?.toString() ?? '—', muted: true),
                        _ when field.column == _activeSpec.titleColumn => TitleCell(
                          row[field.column]?.toString() ?? '',
                        ),
                        _ => ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Text(
                            (row[field.column]?.toString() ?? '').isEmpty ? '—' : row[field.column].toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      },
                    ),
                  DataTableColumnSpec<Map<String, dynamic>>(
                    label: '',
                    cellBuilder: (row) => RowDeleteButton(onPressed: () => _deleteOne(row['id'] as String)),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("Couldn't load $plural."),
                    TextButton(
                      onPressed: () => ref.invalidate(catalogRowsProvider(_activeSpec)),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
