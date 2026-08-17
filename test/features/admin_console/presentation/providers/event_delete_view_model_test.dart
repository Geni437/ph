import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_events_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/event_delete_view_model.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';

import '../../../events/fakes/fake_events_repository.dart';

void main() {
  testWidgets(
    'delete removes the event and re-fetches adminEventsProvider',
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
          .read(eventDeleteViewModelProvider('e1').notifier)
          .delete();

      expect(
        container.read(eventDeleteViewModelProvider('e1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(eventDeleteViewModelProvider('e1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedEventId, 'e1');
      expect(container.read(adminEventsProvider).value, isNotNull);
    },
  );
}
