import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/service_time_form_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a service time and re-fetches '
    'adminServiceTimesProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminServiceTimesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(serviceTimeFormViewModelProvider.notifier)
          .save(data: {'label': 'New Service'});

      expect(
        container.read(serviceTimeFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(serviceTimeFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['label'], 'New Service');
      expect(container.read(adminServiceTimesProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing service time', (
    tester,
  ) async {
    final fakeRepository = FakeChurchHubRepository();
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(serviceTimeFormViewModelProvider.notifier)
        .save(id: 's1', data: {'label': 'Edited'});

    expect(fakeRepository.lastSaveArgs?.id, 's1');
    expect(fakeRepository.lastSaveArgs?.data['label'], 'Edited');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeChurchHubRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        churchHubRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(serviceTimeFormViewModelProvider.notifier)
        .save(data: {'label': 'New Service'});

    expect(
      container.read(serviceTimeFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
