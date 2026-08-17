import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/core/widgets/premium_text_field.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/notifications_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/domain/entities/app_notification.dart';
import 'package:kingdom_platform/features/admin_console/presentation/widgets/notification_admin_form.dart';

import '../../fakes/fake_notifications_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget wrap({
    required FakeNotificationsRepository repository,
    AppNotification? existingNotification,
    VoidCallback? onSaved,
  }) {
    return ProviderScope(
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: NotificationAdminForm(
              existingNotification: existingNotification,
              onSaved: onSaved ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders every field for a new notification', (tester) async {
    await tester.pumpWidget(wrap(repository: FakeNotificationsRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Audience'), findsOneWidget);
    expect(find.text('Send at'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
  });

  testWidgets('prefills fields when editing an existing notification', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        repository: FakeNotificationsRepository(),
        existingNotification: testNotification,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Save Changes'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final titleField = tester.widget<TextFormField>(
      find
          .descendant(
            of: find.widgetWithText(PremiumTextField, 'Title'),
            matching: find.byType(TextFormField),
          )
          .first,
    );
    expect(titleField.controller?.text, testNotification.title);
  });

  testWidgets(
    'shows a validation error when saving with no title',
    (tester) async {
      await tester.pumpWidget(
        wrap(repository: FakeNotificationsRepository()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Schedule'));
      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
    },
  );

  testWidgets(
    'entering a title and body saves and calls onSaved',
    (tester) async {
      final repository = FakeNotificationsRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(repository: repository, onSaved: () => savedCalled = true),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Title'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Sunday Service Reminder',
      );
      await tester.enterText(
        find
            .descendant(
              of: find.widgetWithText(PremiumTextField, 'Body'),
              matching: find.byType(TextFormField),
            )
            .first,
        'Join us at 9am and 11am.',
      );
      await tester.ensureVisible(find.text('Schedule'));
      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();

      expect(repository.lastSaveArgs?.id, isNull);
      expect(repository.lastSaveArgs?.data['title'], 'Sunday Service Reminder');
      expect(savedCalled, isTrue);
    },
  );

  testWidgets(
    'tapping Delete opens a confirm dialog; confirming deletes the '
    'notification',
    (tester) async {
      final repository = FakeNotificationsRepository();
      var savedCalled = false;
      await tester.pumpWidget(
        wrap(
          repository: repository,
          existingNotification: testNotification,
          onSaved: () => savedCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Delete'));
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Delete this notification?'), findsOneWidget);
      expect(repository.lastDeletedNotificationId, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(TextButton, 'Delete'),
        ),
      );
      await tester.pumpAndSettle();

      expect(repository.lastDeletedNotificationId, testNotification.id);
      expect(savedCalled, isTrue);
    },
  );
}
