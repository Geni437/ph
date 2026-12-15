import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kingdom_platform/core/routing/admin_routes.dart';
import 'package:kingdom_platform/desktop_admin/routing/desktop_admin_router.dart';
import 'package:kingdom_platform/desktop_admin/shell/desktop_shell_scaffold.dart';
import 'package:kingdom_platform/features/profile/presentation/providers/current_profile_provider.dart';

void main() {
  // The sidebar and header stay put; only the page area changes, at once,
  // like moving between sections of one app rather than opening windows.
  testWidgets('switching pages keeps one sidebar and swaps only the content', (tester) async {
    tester.view
      ..physicalSize = const Size(1400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final GoRouter router = GoRouter(
      initialLocation: AdminRoutes.prayer,
      routes: [
        desktopShellRoute([
          desktopPage(AdminRoutes.prayer, const Text('PRAYER PAGE')),
          desktopPage(AdminRoutes.events, const Text('EVENTS PAGE')),
        ]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [currentProfileProvider.overrideWith((ref) => Completer<Never>().future)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    final Element shellBefore = tester.element(find.byType(DesktopShellScaffold));

    router.go(AdminRoutes.events);
    await tester.pump();

    expect(find.byType(DesktopShellScaffold), findsOneWidget);
    expect(tester.element(find.byType(DesktopShellScaffold)), same(shellBefore));
    expect(find.text('EVENTS PAGE'), findsOneWidget);
    expect(find.text('PRAYER PAGE'), findsNothing);
    // The header names the page now open (as well as its sidebar entry).
    expect(find.text('Events'), findsNWidgets(2));
  });
}
