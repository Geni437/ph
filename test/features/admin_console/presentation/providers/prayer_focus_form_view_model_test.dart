import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_prophetic_content_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/prayer_focus_form_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'save with no id creates a prayer focus and re-fetches '
    'adminPrayerFocusProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminPrayerFocusProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(prayerFocusFormViewModelProvider.notifier)
          .save(data: {'title': 'New Focus'});

      expect(
        container.read(prayerFocusFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(prayerFocusFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['title'], 'New Focus');
      expect(container.read(adminPrayerFocusProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing prayer focus', (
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
        .read(prayerFocusFormViewModelProvider.notifier)
        .save(id: 'p1', data: {'title': 'Edited'});

    expect(fakeRepository.lastSaveArgs?.id, 'p1');
    expect(fakeRepository.lastSaveArgs?.data['title'], 'Edited');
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
        .read(prayerFocusFormViewModelProvider.notifier)
        .save(data: {'title': 'New Focus'});

    expect(
      container.read(prayerFocusFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
