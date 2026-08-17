import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/catalog_form_view_model.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/catalog_rows_provider.dart';

import '../../fakes/fake_admin_catalog_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a row and re-fetches catalogRowsProvider',
    (tester) async {
      final fakeRepository = FakeAdminCatalogRepository();
      final container = ProviderContainer(
        overrides: [
          adminCatalogRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(catalogRowsProvider(testPlainSpec), (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(catalogFormViewModelProvider(testPlainSpec).notifier)
          .save(data: {'name': 'New Item', 'sort_order': 1});

      expect(
        container.read(catalogFormViewModelProvider(testPlainSpec)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(catalogFormViewModelProvider(testPlainSpec)),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.table, testPlainSpec.table);
      expect(container.read(catalogRowsProvider(testPlainSpec)).value, isNotNull);
    },
  );

  testWidgets('save with an id calls updateRow, not createRow', (tester) async {
    final fakeRepository = FakeAdminCatalogRepository();
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(catalogFormViewModelProvider(testFullSpec), (_, _) {});

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(catalogFormViewModelProvider(testFullSpec).notifier)
        .save(id: 'f1', data: {'title': 'Edited'});
    await tester.pumpAndSettle();

    expect(fakeRepository.lastSaveArgs?.id, 'f1');
    expect(fakeRepository.lastSaveArgs?.table, testFullSpec.table);

    container.dispose();
    await tester.pump();
  });

  testWidgets('save transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeAdminCatalogRepository(
      failureToReturn: const Failure.server(message: 'Save failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    )..listen(catalogFormViewModelProvider(testPlainSpec), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(catalogFormViewModelProvider(testPlainSpec).notifier)
        .save(data: {'name': 'test'});
    await tester.pumpAndSettle();

    final state = container.read(catalogFormViewModelProvider(testPlainSpec));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
