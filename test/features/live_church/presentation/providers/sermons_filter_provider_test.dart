import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermons_filter_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermons_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/state/sermons_filter_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_live_church_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> buildSettledContainer(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
      ],
    )..listen(sermonsProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('with no filter applied, every fetched sermon passes through', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    expect(container.read(filteredSermonsProvider), hasLength(3));

    container.dispose();
    await tester.pump();
  });

  testWidgets('category filter narrows to sermons in that category', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    container.read(sermonsFilterProvider.notifier).setCategory(testCategory.id);

    final filtered = container.read(filteredSermonsProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testSermon.id);

    container.dispose();
    await tester.pump();
  });

  testWidgets('search filter matches title, speaker, or series', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    container
        .read(sermonsFilterProvider.notifier)
        .setSearchQuery('midweek');

    final filtered = container.read(filteredSermonsProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testPodcastSermon.id);

    container.dispose();
    await tester.pump();
  });

  testWidgets('the Podcasts tab excludes sermons with no audio', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    container
        .read(sermonsFilterProvider.notifier)
        .setTab(SermonsTab.podcasts);

    final filteredIds = container
        .read(filteredSermonsProvider)
        .map((sermon) => sermon.id);
    expect(filteredIds, containsAll([testSermon.id, testPodcastSermon.id]));
    expect(filteredIds, isNot(contains(testVideoOnlySermon.id)));

    container.dispose();
    await tester.pump();
  });

  testWidgets('sortBy defaults to newest-first by publishedAt', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    final ids = container.read(filteredSermonsProvider).map((s) => s.id);
    // testVideoOnlySermon (Jan 11) > testPodcastSermon (Jan 7) > testSermon (Jan 4).
    expect(
      ids,
      [testVideoOnlySermon.id, testPodcastSermon.id, testSermon.id],
    );

    container.dispose();
    await tester.pump();
  });

  testWidgets('mostPopular sorts by viewCount descending', (tester) async {
    final repository = FakeLiveChurchRepository()
      ..sermonsToReturn = [
        testSermon.copyWith(viewCount: 5),
        testPodcastSermon.copyWith(viewCount: 40),
        testVideoOnlySermon.copyWith(viewCount: 12),
      ];
    final container = ProviderContainer(
      overrides: [liveChurchRepositoryProvider.overrideWithValue(repository)],
    )..listen(sermonsProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    container.read(sermonsFilterProvider.notifier).setSortBy(SermonsSortBy.mostPopular);

    final ids = container.read(filteredSermonsProvider).map((s) => s.id);
    expect(ids, [testPodcastSermon.id, testVideoOnlySermon.id, testSermon.id]);

    container.dispose();
    await tester.pump();
  });
}
