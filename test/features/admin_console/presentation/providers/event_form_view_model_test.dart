import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_events_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/event_form_view_model.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';

import '../../../events/fakes/fake_events_repository.dart';

void main() {
  testWidgets(
    'save with no id creates an event and re-fetches adminEventsProvider',
    (tester) async {
      final fakeRepository = FakeEventsRepository();
      final container = ProviderContainer(
        overrides: [
          eventsRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminEventsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(eventFormViewModelProvider.notifier)
          .save(data: {'title': 'New Event'});

      expect(
        container.read(eventFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(eventFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['title'], 'New Event');
      expect(container.read(adminEventsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing event', (tester) async {
    final fakeRepository = FakeEventsRepository();
    final container = ProviderContainer(
      overrides: [eventsRepositoryProvider.overrideWithValue(fakeRepository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(eventFormViewModelProvider.notifier)
        .save(id: 'e1', data: {'title': 'Edited Title'});

    expect(fakeRepository.lastSaveArgs?.id, 'e1');
    expect(fakeRepository.lastSaveArgs?.data['title'], 'Edited Title');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeEventsRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [eventsRepositoryProvider.overrideWithValue(fakeRepository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(eventFormViewModelProvider.notifier)
        .save(data: {'title': 'New Event'});

    expect(container.read(eventFormViewModelProvider).hasError, isTrue);
  });
}
