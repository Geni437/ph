import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_funds_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/fund_delete_view_model.dart';
import 'package:kingdom_platform/features/giving/data/repositories/giving_repository_impl.dart';

import '../../../giving/fakes/fake_giving_repository.dart';

void main() {
  testWidgets(
    'delete removes the fund and re-fetches adminFundsProvider',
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
          .read(fundDeleteViewModelProvider('f1').notifier)
          .delete();

      expect(
        container.read(fundDeleteViewModelProvider('f1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(fundDeleteViewModelProvider('f1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedFundId, 'f1');
      expect(container.read(adminFundsProvider).value, isNotNull);
    },
  );
}
