import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/register_view_model_provider.dart';

import '../../fakes/fake_auth_repository.dart';

void main() {
  group('RegisterViewModel', () {
    test('signUp transitions AsyncLoading -> AsyncData on success', () async {
      final fakeRepository = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      final future = container
          .read(registerViewModelProvider.notifier)
          .signUp(
            email: 'a@example.com',
            password: 'password123',
            displayName: 'Ann',
          );

      expect(
        container.read(registerViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;

      expect(
        container.read(registerViewModelProvider),
        const AsyncData<void>(null),
      );
    });

    test('signUp transitions to AsyncError on failure', () async {
      final fakeRepository = FakeAuthRepository(
        failureToReturn: const Failure.server(message: 'Email already registered'),
      );
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeRepository)],
      );
      addTearDown(container.dispose);

      await container
          .read(registerViewModelProvider.notifier)
          .signUp(
            email: 'a@example.com',
            password: 'password123',
            displayName: 'Ann',
          );

      final state = container.read(registerViewModelProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<ServerFailure>());
    });
  });
}
