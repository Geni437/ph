import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/network/connectivity_provider.dart';
import 'package:kingdom_platform/core/widgets/connectivity_banner.dart';

void main() {
  Widget wrap(Stream<bool> onlineStream) {
    return ProviderScope(
      overrides: [isOnlineProvider.overrideWith((ref) => onlineStream)],
      child: const MaterialApp(
        home: Scaffold(body: ConnectivityBanner()),
      ),
    );
  }

  testWidgets('shows nothing while online', (tester) async {
    await tester.pumpWidget(wrap(Stream.value(true)));
    await tester.pump();

    expect(find.text("You're offline"), findsNothing);
  });

  testWidgets('shows the offline banner when offline', (tester) async {
    await tester.pumpWidget(wrap(Stream.value(false)));
    await tester.pump();

    expect(find.text("You're offline"), findsOneWidget);
  });

  testWidgets('tapping retry invalidates the provider', (tester) async {
    await tester.pumpWidget(wrap(Stream.value(false)));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    // Re-check doesn't throw; the underlying stream provider is invalidated
    // and re-subscribed without crashing the widget tree.
    expect(find.text("You're offline"), findsOneWidget);
  });
}
