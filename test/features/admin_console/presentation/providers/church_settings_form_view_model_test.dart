import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/data/repositories/church_settings_repository_impl.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_church_settings_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/church_settings_form_view_model.dart';

import '../../fakes/fake_church_settings_repository.dart';

void main() {
  testWidgets(
    'save updates the settings and re-fetches adminChurchSettingsProvider',
    (tester) async {
      final fakeRepository = FakeChurchSettingsRepository();
      final container = ProviderContainer(
        overrides: [
          churchSettingsRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminChurchSettingsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(churchSettingsFormViewModelProvider.notifier)
          .save({'church_name': 'New Name'});

      expect(
        container.read(churchSettingsFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(churchSettingsFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastUpdateData?['church_name'], 'New Name');
      expect(container.read(adminChurchSettingsProvider).value, isNotNull);
    },
  );

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeChurchSettingsRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        churchSettingsRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(churchSettingsFormViewModelProvider.notifier)
        .save({'church_name': 'New Name'});

    expect(
      container.read(churchSettingsFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
