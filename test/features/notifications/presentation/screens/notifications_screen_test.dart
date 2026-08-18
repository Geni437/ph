import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:kingdom_platform/features/notifications/presentation/screens/notifications_screen.dart';

import '../../fakes/fake_notifications_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap(FakeNotificationsRepository repository) {
    return ProviderScope(
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const NotificationsScreen(),
      ),
    );
  }

  testWidgets('groups notifications into Today and Earlier', (tester) async {
    await tester.pumpWidget(wrap(FakeNotificationsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Earlier'), findsOneWidget);
    expect(find.text(testTodayNotification.title), findsOneWidget);
    expect(find.text(testEarlierNotification.title), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no notifications', (
    tester,
  ) async {
    final repository = FakeNotificationsRepository()
      ..notificationsToReturn = [];
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('Nothing new yet.'), findsOneWidget);
  });

  testWidgets('shows a retry action on failure', (tester) async {
    final repository = FakeNotificationsRepository(
      failureToReturn: const Failure.network(),
    );
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notifications."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
