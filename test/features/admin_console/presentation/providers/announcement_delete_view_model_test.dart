import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_announcements_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/announcement_delete_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'delete removes the announcement and re-fetches '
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
          .read(announcementDeleteViewModelProvider('a1').notifier)
          .delete();

      expect(
        container.read(announcementDeleteViewModelProvider('a1')),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(announcementDeleteViewModelProvider('a1')),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastDeletedAnnouncementId, 'a1');
      expect(container.read(adminAnnouncementsProvider).value, isNotNull);
    },
  );
}
