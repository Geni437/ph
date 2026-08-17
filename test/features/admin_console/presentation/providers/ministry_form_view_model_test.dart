import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_ministries_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/ministry_form_view_model.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';

import '../../../ministries/fakes/fake_ministries_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a ministry and re-fetches adminMinistriesProvider',
    (tester) async {
      final fakeRepository = FakeMinistriesRepository();
      final container = ProviderContainer(
        overrides: [
          ministriesRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminMinistriesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(ministryFormViewModelProvider.notifier)
          .save(data: {'name': 'New Ministry'});

      expect(
        container.read(ministryFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(ministryFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['name'], 'New Ministry');
      expect(container.read(adminMinistriesProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing ministry', (
    tester,
  ) async {
    final fakeRepository = FakeMinistriesRepository();
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(ministryFormViewModelProvider.notifier)
        .save(id: 'm1', data: {'name': 'Edited'});

    expect(fakeRepository.lastSaveArgs?.id, 'm1');
    expect(fakeRepository.lastSaveArgs?.data['name'], 'Edited');
  });

  testWidgets('a repository failure surfaces as AsyncError', (tester) async {
    final fakeRepository = FakeMinistriesRepository(
      failureToReturn: const Failure.network(message: 'offline'),
    );
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(ministryFormViewModelProvider.notifier)
        .save(data: {'name': 'New Ministry'});

    expect(
      container.read(ministryFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
