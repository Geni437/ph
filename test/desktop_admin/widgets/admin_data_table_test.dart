import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/widgets/admin_data_table.dart';

class _Row {
  const _Row(this.id, this.name);
  final String id;
  final String name;
}

void main() {
  const rows = [_Row('1', 'Banana'), _Row('2', 'Apple'), _Row('3', 'Cherry')];

  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(body: SizedBox(height: 600, child: child)),
    );
  }

  testWidgets('renders every row', (tester) async {
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: rows,
          rowId: (r) => r.id,
          columns: [
            DataTableColumnSpec<_Row>(label: 'Name', cellBuilder: (r) => Text(r.name)),
          ],
        ),
      ),
    );

    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('Cherry'), findsOneWidget);
  });

  testWidgets('shows the empty message when there are no rows', (tester) async {
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: const [],
          rowId: (r) => r.id,
          emptyMessage: 'Nothing yet.',
          columns: [
            DataTableColumnSpec<_Row>(label: 'Name', cellBuilder: (r) => Text(r.name)),
          ],
        ),
      ),
    );

    expect(find.text('Nothing yet.'), findsOneWidget);
  });

  testWidgets('search filters rows by the searchable text', (tester) async {
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: rows,
          rowId: (r) => r.id,
          searchableText: (r) => r.name,
          columns: [
            DataTableColumnSpec<_Row>(label: 'Name', cellBuilder: (r) => Text(r.name)),
          ],
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pumpAndSettle();

    expect(find.text('Banana'), findsOneWidget);
    expect(find.text('Apple'), findsNothing);
    expect(find.text('Cherry'), findsNothing);
  });

  testWidgets('tapping a column header sorts by its comparator', (tester) async {
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: rows,
          rowId: (r) => r.id,
          columns: [
            DataTableColumnSpec<_Row>(
              label: 'Name',
              comparator: (a, b) => a.name.compareTo(b.name),
              cellBuilder: (r) => Text(r.name),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();

    final List<Text> cells = tester
        .widgetList<Text>(find.descendant(of: find.byType(DataTable), matching: find.byType(Text)))
        .where((t) => t.data != 'Name')
        .toList();
    expect(cells.first.data, 'Apple');
  });

  testWidgets('checking a row calls onSelectionChanged with its id', (tester) async {
    Set<String>? changedTo;
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: rows,
          rowId: (r) => r.id,
          selectable: true,
          onSelectionChanged: (ids) => changedTo = ids,
          columns: [
            DataTableColumnSpec<_Row>(label: 'Name', cellBuilder: (r) => Text(r.name)),
          ],
        ),
      ),
    );

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(changedTo, isNotNull);
    expect(changedTo!.length, 1);
  });

  testWidgets('tapping a cell calls onRowTap with that row', (tester) async {
    _Row? tapped;
    await tester.pumpWidget(
      wrap(
        AdminDataTable<_Row>(
          rows: rows,
          rowId: (r) => r.id,
          onRowTap: (r) => tapped = r,
          columns: [
            DataTableColumnSpec<_Row>(label: 'Name', cellBuilder: (r) => Text(r.name)),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Apple'));
    await tester.pumpAndSettle();

    expect(tapped?.name, 'Apple');
  });
}
