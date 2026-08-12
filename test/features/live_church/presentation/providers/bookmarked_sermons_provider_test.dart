import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/bookmarked_sermons_provider.dart';

import '../../fakes/fake_live_church_repository.dart';

void main() {
  testWidgets('toggle adds a bookmark, then toggling again removes it', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(bookmarkedSermonsProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    expect(container.read(bookmarkedSermonsProvider).value, isEmpty);

    await container
        .read(bookmarkToggleProvider.notifier)
        .toggle(sermonId: testSermon.id, isBookmarked: false);
    await tester.pumpAndSettle();

    expect(
      container.read(bookmarkedSermonsProvider).value?.map((s) => s.id),
      contains(testSermon.id),
    );

    await container
        .read(bookmarkToggleProvider.notifier)
        .toggle(sermonId: testSermon.id, isBookmarked: true);
    await tester.pumpAndSettle();

    expect(
      container.read(bookmarkedSermonsProvider).value?.map((s) => s.id),
      isNot(contains(testSermon.id)),
    );

    container.dispose();
    await tester.pump();
  });
}
