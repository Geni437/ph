import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_funds_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/fund_form_view_model.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';

import '../../../giving/fakes/fake_giving_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a fund and re-fetches adminFundsProvider',
    (tester) async {
      final fakeRepository = FakeGivingRepository();
      final container = ProviderContainer(
        overrides: [
          givingRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminFundsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(fundFormViewModelProvider.notifier)
          .save(data: {'name': 'New Fund'});

      expect(
        container.read(fundFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(fundFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['name'], 'New Fund');
      expect(container.read(adminFundsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing fund', (tester) async {
    final fakeRepository = FakeGivingRepository();
    final container = ProviderContainer(
      overrides: [givingRepositoryProvider.overrideWithValue(fakeRepository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(fundFormViewModelProvider.notifier)
        .save(id: 'f1', data: {'name': 'Edited'});

    expect(fakeRepository.lastSaveArgs?.id, 'f1');
    expect(fakeRepository.lastSaveArgs?.data['name'], 'Edited');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeGivingRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [givingRepositoryProvider.overrideWithValue(fakeRepository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(fundFormViewModelProvider.notifier)
        .save(data: {'name': 'New Fund'});

    expect(container.read(fundFormViewModelProvider).hasError, isTrue);
  });
}
