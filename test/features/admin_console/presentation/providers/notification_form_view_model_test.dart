import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/notifications_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_notifications_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/notification_form_view_model.dart';

import '../../fakes/fake_notifications_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a notification and re-fetches '
    'adminNotificationsProvider',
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
          .read(notificationFormViewModelProvider.notifier)
          .save(data: {'title': 'New Notification'});

      expect(
        container.read(notificationFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(notificationFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['title'], 'New Notification');
      expect(container.read(adminNotificationsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing notification', (
    tester,
  ) async {
    final fakeRepository = FakeNotificationsRepository();
    final container = ProviderContainer(
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(notificationFormViewModelProvider.notifier)
        .save(id: 'n1', data: {'title': 'Edited Title'});

    expect(fakeRepository.lastSaveArgs?.id, 'n1');
    expect(fakeRepository.lastSaveArgs?.data['title'], 'Edited Title');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeNotificationsRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        notificationsRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(notificationFormViewModelProvider.notifier)
        .save(data: {'title': 'New Notification'});

    expect(
      container.read(notificationFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
