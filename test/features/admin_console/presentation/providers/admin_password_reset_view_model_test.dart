import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_password_reset_view_model.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../auth/fakes/fake_auth_repository.dart';

void main() {
  group('AdminPasswordResetViewModel', () {
    test('sendResetEmail transitions AsyncLoading -> AsyncData on success', () async {
      final fakeRepository = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      final future = container
          .read(adminPasswordResetViewModelProvider('user-1').notifier)
          .sendResetEmail('member@kingdomplatform.app');

      expect(
        container.read(adminPasswordResetViewModelProvider('user-1')),
        const AsyncLoading<void>(),
      );

      await future;

      expect(
        container.read(adminPasswordResetViewModelProvider('user-1')),
        const AsyncData<void>(null),
      );
    });

    test('sendResetEmail transitions to AsyncError on failure', () async {
      final fakeRepository = FakeAuthRepository(
        failureToReturn: const Failure.server(message: 'Could not send email'),
      );
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      await container
          .read(adminPasswordResetViewModelProvider('user-1').notifier)
          .sendResetEmail('member@kingdomplatform.app');

      final state = container.read(adminPasswordResetViewModelProvider('user-1'));
      expect(state.hasError, isTrue);
      expect(state.error, isA<ServerFailure>());
    });
  });
}
