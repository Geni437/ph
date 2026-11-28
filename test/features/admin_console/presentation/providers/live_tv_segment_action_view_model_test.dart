import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/live_tv_segment_provider.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/live_tv_segment_repository_impl.dart';
import 'package:kingdom_platform/features/church_hub/presentation/providers/live_tv_segments_provider.dart';

import '../../../church_hub/fakes/fake_live_tv_segment_repository.dart';

void main() {
  testWidgets('goLive creates a new segment and re-fetches liveTvSegmentsProvider', (
    tester,
  ) async {
    final fakeRepository = FakeLiveTvSegmentRepository();
    final container = ProviderContainer(
      overrides: [liveTvSegmentRepositoryProvider.overrideWithValue(fakeRepository)],
    )..listen(liveTvSegmentsProvider, (_, _) {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    final future = container
        .read(liveTvSegmentActionViewModelProvider.notifier)
        .goLive(title: 'Sunday Service', youtubeVideoId: 'abc123');

    expect(
      container.read(liveTvSegmentActionViewModelProvider),
      const AsyncLoading<void>(),
    );

    await future;
    await tester.pumpAndSettle();

    expect(
      container.read(liveTvSegmentActionViewModelProvider),
      const AsyncData<void>(null),
    );
    expect(fakeRepository.lastGoLiveArgs?.title, 'Sunday Service');
    expect(fakeRepository.lastGoLiveArgs?.youtubeVideoId, 'abc123');
    expect(container.read(liveTvSegmentsProvider).value, isNotNull);
  });

  testWidgets('archive archives the segment and re-fetches liveTvSegmentsProvider', (
    tester,
  ) async {
    final fakeRepository = FakeLiveTvSegmentRepository();
    final container = ProviderContainer(
      overrides: [liveTvSegmentRepositoryProvider.overrideWithValue(fakeRepository)],
    )..listen(liveTvSegmentsProvider, (_, _) {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(liveTvSegmentActionViewModelProvider.notifier)
        .archive('seg-live');
    await tester.pumpAndSettle();

    expect(fakeRepository.lastArchivedSegmentId, 'seg-live');
    expect(container.read(liveTvSegmentsProvider).value, isNotNull);
  });

  testWidgets('delete deletes the segment and re-fetches liveTvSegmentsProvider', (
    tester,
  ) async {
    final fakeRepository = FakeLiveTvSegmentRepository();
    final container = ProviderContainer(
      overrides: [liveTvSegmentRepositoryProvider.overrideWithValue(fakeRepository)],
    )..listen(liveTvSegmentsProvider, (_, _) {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(liveTvSegmentActionViewModelProvider.notifier)
        .delete('seg-archived');
    await tester.pumpAndSettle();

    expect(fakeRepository.lastDeletedSegmentId, 'seg-archived');
    expect(container.read(liveTvSegmentsProvider).value, isNotNull);
  });
}
