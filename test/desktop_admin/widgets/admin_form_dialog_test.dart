import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/widgets/admin_form_dialog.dart';

void main() {
  Widget wrap() {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showAdminFormDialog(
              context: context,
              title: 'Edit Thing',
              child: const Text('Form body'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the title and the form body', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Thing'), findsOneWidget);
    expect(find.text('Form body'), findsOneWidget);
  });

  testWidgets('the close button dismisses the dialog', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Thing'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Edit Thing'), findsNothing);
  });
}
