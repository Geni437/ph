import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_sermons_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/sermon_delete_view_model.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';

import '../../../live_church/fakes/fake_live_church_repository.dart';

void main() {
  testWidgets(
    'delete removes the sermon and re-fetches adminSermonsProvider',
    (tester) async {
      final fakeRepository = FakeLiveChurchRepository();
      final container = ProviderContainer(
        overrides: [
          liveChurchRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminSermonsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(sermonDeleteViewModelProvider('s1').notifier)
          .delete();

      expect(
        container.read(sermonDeleteViewModelProvider('s1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(sermonDeleteViewModelProvider('s1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedSermonId, 's1');
      expect(container.read(adminSermonsProvider).value, isNotNull);
    },
  );
}
