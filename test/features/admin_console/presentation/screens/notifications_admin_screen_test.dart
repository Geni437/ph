import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/notifications_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/screens/notifications_admin_screen.dart';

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
        home: const NotificationsAdminScreen(),
      ),
    );
  }

  testWidgets('renders every notification with its audience and status', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(FakeNotificationsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Sunday Service Reminder'), findsOneWidget);
    expect(find.text('New Sermon Series'), findsOneWidget);
    expect(find.textContaining('Sent'), findsOneWidget);
    expect(find.textContaining('Scheduled'), findsOneWidget);
    expect(find.textContaining('Members'), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no notifications', (
    tester,
  ) async {
    final repository = FakeNotificationsRepository()..notificationsToReturn = [];
    await tester.pumpWidget(wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('No notifications yet.'), findsOneWidget);
  });
}
