import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_ministries_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/ministry_delete_view_model.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';

import '../../../ministries/fakes/fake_ministries_repository.dart';

void main() {
  testWidgets(
    'delete removes the ministry and re-fetches adminMinistriesProvider',
    (tester) async {
      final fakeRepository = FakeMinistriesRepository();
      final container = ProviderContainer(
        overrides: [
          ministriesRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminMinistriesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(ministryDeleteViewModelProvider('m1').notifier)
          .delete();

      expect(
        container.read(ministryDeleteViewModelProvider('m1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(ministryDeleteViewModelProvider('m1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedMinistryId, 'm1');
      expect(container.read(adminMinistriesProvider).value, isNotNull);
    },
  );
}
