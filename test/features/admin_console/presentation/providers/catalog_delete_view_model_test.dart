import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/catalog_delete_view_model.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/catalog_rows_provider.dart';

import '../../fakes/fake_admin_catalog_repository.dart';

void main() {
  testWidgets(
    'delete transitions AsyncLoading -> AsyncData and re-fetches catalogRowsProvider',
    (tester) async {
      final fakeRepository = FakeAdminCatalogRepository();
      final container = ProviderContainer(
        overrides: [
          adminCatalogRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(catalogRowsProvider(testPlainSpec), (_, _) {});

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(catalogDeleteViewModelProvider(testPlainSpec, 'p1').notifier)
          .delete();

      expect(
        container.read(catalogDeleteViewModelProvider(testPlainSpec, 'p1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(catalogDeleteViewModelProvider(testPlainSpec, 'p1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeleteArgs?.id, 'p1');
      expect(fakeRepository.lastDeleteArgs?.table, testPlainSpec.table);

      container.dispose();
      await tester.pump();
    },
  );

  testWidgets('delete transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeAdminCatalogRepository(
      failureToReturn: const Failure.server(message: 'Delete failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(catalogDeleteViewModelProvider(testPlainSpec, 'p1'), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(catalogDeleteViewModelProvider(testPlainSpec, 'p1').notifier)
        .delete();
    await tester.pumpAndSettle();

    final state = container.read(
      catalogDeleteViewModelProvider(testPlainSpec, 'p1'),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
