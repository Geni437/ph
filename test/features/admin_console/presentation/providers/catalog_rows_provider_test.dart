import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_catalog_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/catalog_rows_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_admin_catalog_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository rows for a plain spec', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(
          FakeAdminCatalogRepository(),
        ),
      ],
    );

    final state = await settled(
      tester,
      container,
      catalogRowsProvider(testPlainSpec),
    );

    expect(state.value, [testPlainRow]);
  });

  testWidgets('resolves independently per spec (family isolation)', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(
          FakeAdminCatalogRepository(),
        ),
      ],
    );

    final state = await settled(
      tester,
      container,
      catalogRowsProvider(testFullSpec),
    );

    expect(state.value, [testFullRow]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        adminCatalogRepositoryProvider.overrideWithValue(
          FakeAdminCatalogRepository(failureToReturn: const Failure.unexpected()),
        ),
      ],
    );

    final state = await settled(
      tester,
      container,
      catalogRowsProvider(testPlainSpec),
    );

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
