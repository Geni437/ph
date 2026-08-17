import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import 'package:kingdom_platform/features/admin_console/presentation/providers/live_stream_status_form_view_model.dart';
import 'package:kingdom_platform/features/church_hub/data/repositories/church_hub_repository_impl.dart';

import '../../../church_hub/fakes/fake_church_hub_repository.dart';

void main() {
  testWidgets(
    'save updates the status and re-fetches adminLiveStreamStatusProvider',
    (tester) async {
      final fakeRepository = FakeChurchHubRepository();
      final container = ProviderContainer(
        overrides: [
          churchHubRepositoryProvider.overrideWithValue(fakeRepository),
        ],
      )..listen(adminLiveStreamStatusProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      final future = container
          .read(liveStreamStatusFormViewModelProvider.notifier)
          .save({'is_live': true});

      expect(
        container.read(liveStreamStatusFormViewModelProvider),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(liveStreamStatusFormViewModelProvider),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.lastLiveStreamStatusUpdate?['is_live'], isTrue);
      expect(container.read(adminLiveStreamStatusProvider).value, isNotNull);
    },
  );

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
        .read(liveStreamStatusFormViewModelProvider.notifier)
        .save({'is_live': true});

    expect(
      container.read(liveStreamStatusFormViewModelProvider).hasError,
      isTrue,
    );
  });
}
