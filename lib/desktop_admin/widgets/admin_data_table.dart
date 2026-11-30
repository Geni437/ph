import 'package:flutter/material.dart';

import '../../core/theming/app_spacing.dart';

/// One column of an [AdminDataTable]. Omit [comparator] for a column that
/// can't be sorted (e.g. an actions column).
class DataTableColumnSpec<T> {
  const DataTableColumnSpec({
    required this.label,
    required this.cellBuilder,
    this.comparator,
    this.flex,
  });

  final String label;

  /// Share of the table's spare width this column takes. Defaults to 1 for
  /// labelled columns and 0 for an unlabelled actions column, so leftover
  /// space never pads the checkbox or delete columns.
  final double? flex;
  final Widget Function(T row) cellBuilder;
  final Comparator<T>? comparator;
}

/// Generic sortable/filterable/paginated table with optional row
/// selection for bulk actions — the shared vocabulary every desktop
/// module's list view is built on, in place of mobile's `ListView` of
/// `PremiumCard` tiles. Columns and cells are driven entirely by
/// [columns], the same "one config drives the widget" approach
/// `CatalogTableSpec` already uses for the mobile catalog screens.
class AdminDataTable<T> extends StatefulWidget {
  const AdminDataTable({
    required this.rows,
    required this.columns,
    required this.rowId,
    this.onRowTap,
    this.searchableText,
    this.searchHint = 'Search',
    this.selectable = false,
    this.selectedIds = const {},
    this.onSelectionChanged,
    this.isRowSelectable,
    this.emptyMessage = 'Nothing here yet.',
    this.rowsPerPage = 25,
    this.actions = const [],
    this.initialSortColumn,
    this.initialSortAscending = true,
    super.key,
  });

  final List<T> rows;
  final List<DataTableColumnSpec<T>> columns;
  final String Function(T row) rowId;
  final void Function(T row)? onRowTap;

  /// When set, shows a search box above the table filtering rows whose
  /// text (case-insensitively) contains the query.
  final String Function(T row)? searchableText;
  final String searchHint;

  final bool selectable;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>>? onSelectionChanged;

  /// Excludes specific rows from selection (e.g. an admin's own row on
  /// the Users table) without hiding them from the table entirely.
  final bool Function(T row)? isRowSelectable;

  final String emptyMessage;
  final int rowsPerPage;

  /// Buttons at the right end of the toolbar (e.g. "Add sermon"). Shown on
  /// the empty state too, so the first item can always be created.
  final List<Widget> actions;

  /// Column the rows are sorted by when the table first shows, so a list
  /// opens in the order members see it (e.g. by sort order or weekday).
  final int? initialSortColumn;
  final bool initialSortAscending;

  @override
  State<AdminDataTable<T>> createState() => _AdminDataTableState<T>();
}

class _AdminDataTableState<T> extends State<AdminDataTable<T>> {
  String _query = '';
  late int? _sortColumnIndex = widget.initialSortColumn;
  late bool _sortAscending = widget.initialSortAscending;
  int _page = 0;

  List<T> get _visibleRows {
    Iterable<T> result = widget.rows;
    final String Function(T row)? searchableText = widget.searchableText;
    if (searchableText != null && _query.isNotEmpty) {
      final String q = _query.toLowerCase();
      result = result.where(
        (row) => searchableText(row).toLowerCase().contains(q),
      );
    }
    final List<T> list = result.toList();
    final int? sortIndex = _sortColumnIndex;
    if (sortIndex != null) {
      final Comparator<T>? comparator = widget.columns[sortIndex].comparator;
      if (comparator != null) {
        list.sort(_sortAscending ? comparator : (a, b) => comparator(b, a));
      }
    }
    return list;
  }

  double? _flexOf(DataTableColumnSpec<T> column) {
    final double f = column.flex ?? (column.label.isEmpty ? 0 : 1);
    return f > 0 ? f : null;
  }

  void _toggleSort(int columnIndex) {
    if (widget.columns[columnIndex].comparator == null) return;
    setState(() {
      if (_sortColumnIndex == columnIndex) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumnIndex = columnIndex;
        _sortAscending = true;
      }
    });
  }

  void _toggleRowSelection(String id, bool? selected) {
    final Set<String> next = Set<String>.of(widget.selectedIds);
    if (selected ?? false) {
      next.add(id);
    } else {
      next.remove(id);
    }
    widget.onSelectionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    // The table sits on its own card: white on the ivory page, hairline edge.
    Widget card(Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? scheme.surfaceContainer : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
    );

    Widget actionsRow() => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < widget.actions.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          widget.actions[i],
        ],
      ],
    );

    if (widget.rows.isEmpty) {
      return card(
        SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl * 2, horizontal: AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined, size: 36, color: scheme.onSurfaceVariant),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.emptyMessage,
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (widget.actions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  actionsRow(),
                ],
              ],
            ),
          ),
        ),
      );
    }

    final List<T> visible = _visibleRows;
    final int totalPages = visible.isEmpty ? 1 : (visible.length / widget.rowsPerPage).ceil();
    final int page = _page.clamp(0, totalPages - 1);
    final List<T> pageRows = visible.skip(page * widget.rowsPerPage).take(widget.rowsPerPage).toList();
    final int first = visible.isEmpty ? 0 : page * widget.rowsPerPage + 1;
    final int last = page * widget.rowsPerPage + pageRows.length;

    return card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Toolbar: search on the left, count on the right.
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
            child: Row(
              children: [
                if (widget.searchableText != null)
                  SizedBox(
                    width: 320,
                    height: 40,
                    child: TextField(
                      style: text.bodyMedium,
                      textAlignVertical: TextAlignVertical.center,
                      decoration: InputDecoration(
                        hintText: widget.searchHint,
                        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        prefixIcon: const Icon(Icons.search, size: 20),
                        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (value) => setState(() {
                        _query = value;
                        _page = 0;
                      }),
                    ),
                  ),
                const Spacer(),
                Text(
                  _query.isEmpty
                      ? '${widget.rows.length} ${widget.rows.length == 1 ? 'item' : 'items'}'
                      : '${visible.length} of ${widget.rows.length}',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (widget.actions.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.lg),
                  actionsRow(),
                ],
              ],
            ),
          ),
          Divider(height: 1, color: scheme.outlineVariant),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Text(
                'Nothing matches "$_query".',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            )
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      // Fill the card's width instead of hugging the left edge.
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: DataTable(
                        showCheckboxColumn: widget.selectable,
                        sortColumnIndex: _sortColumnIndex,
                        sortAscending: _sortAscending,
                        headingRowHeight: 44,
                        dataRowMinHeight: 52,
                        dataRowMaxHeight: 64,
                        horizontalMargin: AppSpacing.lg,
                        columnSpacing: AppSpacing.xl,
                        dividerThickness: 1,
                        headingRowColor: WidgetStatePropertyAll(
                          scheme.surfaceContainer.withValues(alpha: dark ? 1 : 0.6),
                        ),
                        headingTextStyle: text.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                        dataTextStyle: text.bodyMedium,
                        dataRowColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected))
                            return scheme.primaryContainer.withValues(alpha: 0.5);
                          if (states.contains(WidgetState.hovered))
                            return scheme.surfaceContainer.withValues(alpha: 0.5);
                          return null;
                        }),
                        columns: [
                          for (final column in widget.columns)
                            DataColumn(
                              columnWidth: IntrinsicColumnWidth(flex: _flexOf(column)),
                              label: Text(column.label),
                              onSort: column.comparator == null ? null : (columnIndex, _) => _toggleSort(columnIndex),
                            ),
                        ],
                        rows: [
                          for (final row in pageRows)
                            DataRow(
                              selected: widget.selectedIds.contains(widget.rowId(row)),
                              onSelectChanged: widget.selectable && (widget.isRowSelectable?.call(row) ?? true)
                                  ? (selected) => _toggleRowSelection(widget.rowId(row), selected)
                                  : null,
                              cells: [
                                for (final column in widget.columns)
                                  DataCell(
                                    column.cellBuilder(row),
                                    onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (totalPages > 1) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Text(
                    'Showing $first–$last of ${visible.length}',
                    style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Previous page',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: page > 0 ? () => setState(() => _page = page - 1) : null,
                  ),
                  Text('${page + 1} / $totalPages', style: text.bodySmall),
                  IconButton(
                    tooltip: 'Next page',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: page < totalPages - 1 ? () => setState(() => _page = page + 1) : null,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
