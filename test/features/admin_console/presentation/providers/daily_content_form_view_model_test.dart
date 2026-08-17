import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_prophetic_content_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/daily_content_form_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'save with no id creates an entry and re-fetches adminDailyContentProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminDailyContentProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(dailyContentFormViewModelProvider.notifier)
          .save(data: {'body': 'New verse'});

      expect(
        container.read(dailyContentFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(dailyContentFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['body'], 'New verse');
      expect(container.read(adminDailyContentProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing entry', (tester) async {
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
        .read(dailyContentFormViewModelProvider.notifier)
        .save(id: 'd1', data: {'body': 'Edited'});

    expect(fakeRepository.lastSaveArgs?.id, 'd1');
    expect(fakeRepository.lastSaveArgs?.data['body'], 'Edited');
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
        .read(dailyContentFormViewModelProvider.notifier)
        .save(data: {'body': 'New verse'});

    expect(
      container.read(dailyContentFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
