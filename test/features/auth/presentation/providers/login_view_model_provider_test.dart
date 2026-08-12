import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/login_view_model_provider.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  group('LoginViewModel', () {
    test('signIn transitions AsyncLoading -> AsyncData on success', () async {
      final fakeRepository = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      final future = container
          .read(loginViewModelProvider.notifier)
          .signIn(email: 'a@example.com', password: 'password123');

      expect(
        container.read(loginViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;

      expect(container.read(loginViewModelProvider), const AsyncData<void>(null));
    });

    test('signIn transitions to AsyncError on failure', () async {
      final fakeRepository = FakeAuthRepository(
        failureToReturn: const Failure.server(message: 'Invalid credentials'),
      );
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      await container
          .read(loginViewModelProvider.notifier)
          .signIn(email: 'a@example.com', password: 'wrong-password');

      final state = container.read(loginViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<ServerFailure>());
    });
  });
}
