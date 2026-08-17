import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/service_time_delete_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'delete removes the service time and re-fetches '
    'adminServiceTimesProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminServiceTimesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(serviceTimeDeleteViewModelProvider('s1').notifier)
          .delete();

      expect(
        container.read(serviceTimeDeleteViewModelProvider('s1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(serviceTimeDeleteViewModelProvider('s1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedServiceTimeId, 's1');
      expect(container.read(adminServiceTimesProvider).value, isNotNull);
    },
  );
}
