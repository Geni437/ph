import 'package:flutter/material.dart';

import '../../core/theming/app_spacing.dart';

/// One column of an [AdminDataTable]. Omit [comparator] for a column that
/// can't be sorted (e.g. an actions column).
class DataTableColumnSpec<T> {
  const DataTableColumnSpec({
    required this.label,
    required this.cellBuilder,
    this.comparator,
  });

  final String label;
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

  @override
  State<AdminDataTable<T>> createState() => _AdminDataTableState<T>();
}

class _AdminDataTableState<T> extends State<AdminDataTable<T>> {
  String _query = '';
  int? _sortColumnIndex;
  bool _sortAscending = true;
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
    if (widget.rows.isEmpty) {
      return Center(child: Text(widget.emptyMessage));
    }

    final List<T> visible = _visibleRows;
    final int totalPages = visible.isEmpty
        ? 1
        : (visible.length / widget.rowsPerPage).ceil();
    final int page = _page.clamp(0, totalPages - 1);
    final List<T> pageRows = visible
        .skip(page * widget.rowsPerPage)
        .take(widget.rowsPerPage)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.searchableText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SizedBox(
              width: 320,
              child: TextField(
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() {
                  _query = value;
                  _page = 0;
                }),
              ),
            ),
          ),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text('No results for "$_query".'),
          )
        else
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  showCheckboxColumn: widget.selectable,
                  sortColumnIndex: _sortColumnIndex,
                  sortAscending: _sortAscending,
                  columns: [
                    for (final column in widget.columns)
                      DataColumn(
                        label: Text(column.label),
                        onSort: column.comparator == null
                            ? null
                            : (columnIndex, _) => _toggleSort(columnIndex),
                      ),
                  ],
                  rows: [
                    for (final row in pageRows)
                      DataRow(
                        selected: widget.selectedIds.contains(
                          widget.rowId(row),
                        ),
                        onSelectChanged:
                            widget.selectable &&
                                (widget.isRowSelectable?.call(row) ?? true)
                            ? (selected) =>
                                  _toggleRowSelection(widget.rowId(row), selected)
                            : null,
                        cells: [
                          for (final column in widget.columns)
                            DataCell(
                              column.cellBuilder(row),
                              onTap: widget.onRowTap == null
                                  ? null
                                  : () => widget.onRowTap!(row),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (totalPages > 1)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Page ${page + 1} of $totalPages'),
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: page > 0
                      ? () => setState(() => _page = page - 1)
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: page < totalPages - 1
                      ? () => setState(() => _page = page + 1)
                      : null,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
