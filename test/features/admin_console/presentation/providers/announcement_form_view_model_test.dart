import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_announcements_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/announcement_form_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'save with no id creates an announcement and re-fetches '
    'adminAnnouncementsProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminAnnouncementsProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(announcementFormViewModelProvider.notifier)
          .save(data: {'title': 'New Announcement'});

      expect(
        container.read(announcementFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(announcementFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastSaveArgs?.id, isNull);
      expect(fakeRepository.lastSaveArgs?.data['title'], 'New Announcement');
      expect(container.read(adminAnnouncementsProvider).value, isNotNull);
    },
  );

  testWidgets('save with an id updates the existing announcement', (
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
        .read(announcementFormViewModelProvider.notifier)
        .save(id: 'a1', data: {'title': 'Edited Title'});

    expect(fakeRepository.lastSaveArgs?.id, 'a1');
    expect(fakeRepository.lastSaveArgs?.data['title'], 'Edited Title');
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
        .read(announcementFormViewModelProvider.notifier)
        .save(data: {'title': 'New Announcement'});

    expect(
      container.read(announcementFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
