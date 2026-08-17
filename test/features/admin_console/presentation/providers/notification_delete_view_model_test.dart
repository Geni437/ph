import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/notifications_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_notifications_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/notification_delete_view_model.dart';

import '../../fakes/fake_notifications_repository.dart';

void main() {
  testWidgets(
    'delete removes the notification and re-fetches adminNotificationsProvider',
    (tester) async {
      final fakeRepository = FakeNotificationsRepository();
      final container = ProviderContainer(
        overrides: [
          notificationsRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminNotificationsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(notificationDeleteViewModelProvider('n1').notifier)
          .delete();

      expect(
        container.read(notificationDeleteViewModelProvider('n1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(notificationDeleteViewModelProvider('n1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedNotificationId, 'n1');
      expect(container.read(adminNotificationsProvider).value, isNotNull);
    },
  );
}
