import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

  testWidgets('inside the menu shell, saving closes the dialog and keeps the '
      'page (the page closing it with its own context used to leave black)', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/courses',
      routes: [
        ShellRoute(
          builder: (context, state, child) => Scaffold(
            body: Row(children: [const Text('Menu'), Expanded(child: child)]),
          ),
          routes: [
            GoRoute(
              path: '/courses',
              builder: (context, state) => Builder(
                builder: (pageContext) => Column(
                  children: [
                    const Text('Courses page'),
                    ElevatedButton(
                      onPressed: () => showAdminFormDialog(
                        context: pageContext,
                        title: 'Edit Course',
                        child: TextButton(
                          // What every admin form does on save.
                          onPressed: () => Navigator.of(pageContext).pop(),
                          child: const Text('Save'),
                        ),
                      ),
                      child: const Text('Open'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Course'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Course'), findsNothing);
    expect(find.text('Courses page'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
  });
}
