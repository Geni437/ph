import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/admin_users_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_users_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/user_role_view_model.dart';
import 'package:kingdom_platform/features/profile/domain/entities/profile.dart';

import '../../fakes/fake_admin_users_repository.dart';

void main() {
  testWidgets(
    'updateRole transitions AsyncLoading -> AsyncData and re-fetches adminUsersProvider',
    (tester) async {
      final fakeRepository = FakeAdminUsersRepository();
      final container = ProviderContainer(
        overrides: [
          adminUsersRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminUsersProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(userRoleViewModelProvider('u1').notifier)
          .updateRole(UserRole.admin);

      expect(
        container.read(userRoleViewModelProvider('u1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(userRoleViewModelProvider('u1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastUpdateArgs?.userId, 'u1');
      expect(fakeRepository.lastUpdateArgs?.role, UserRole.admin);
      expect(container.read(adminUsersProvider).value, isNotNull);
    },
  );

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeAdminUsersRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        adminUsersRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(userRoleViewModelProvider('u1').notifier)
        .updateRole(UserRole.member);

    expect(container.read(userRoleViewModelProvider('u1')).hasError, isTrue);
  });
}
