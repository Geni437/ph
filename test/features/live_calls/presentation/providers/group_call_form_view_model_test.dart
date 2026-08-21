import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_detail_provider.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_form_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_calls_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets(
    'creating a session (no id) invalidates groupCallsProvider only',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [liveCallsRepositoryProvider.overrideWithValue(fakeRepository)],
      )..listen(groupCallsProvider, (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getGroupCallsCallCount, 1);

      await container
          .read(groupCallFormViewModelProvider.notifier)
          .save(data: {'title': 'New Session'});
      await tester.pumpAndSettle();

      expect(fakeRepository.createGroupCallCallCount, 1);
      expect(fakeRepository.getGroupCallsCallCount, 2);
    },
  );

  testWidgets(
    'editing a session (id present) invalidates both groupCallsProvider and '
    'groupCallDetailProvider(id) -- a session edited from its detail screen '
    'must not show stale data after popping back',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [liveCallsRepositoryProvider.overrideWithValue(fakeRepository)],
      )
        ..listen(groupCallsProvider, (_, _) {})
        ..listen(groupCallDetailProvider(testGroupCall.id), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getGroupCallsCallCount, 1);
      expect(fakeRepository.getGroupCallDetailCallCount, 1);

      await container
          .read(groupCallFormViewModelProvider.notifier)
          .save(id: testGroupCall.id, data: {'title': 'Renamed Session'});
      await tester.pumpAndSettle();

      expect(fakeRepository.updateGroupCallCallCount, 1);
      expect(fakeRepository.getGroupCallsCallCount, 2);
      expect(fakeRepository.getGroupCallDetailCallCount, 2);
    },
  );

  testWidgets('save transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeLiveCallsRepository(
      failureToReturn: const Failure.server(message: 'Save failed.'),
    );
    final container = ProviderContainer(
      overrides: [liveCallsRepositoryProvider.overrideWithValue(fakeRepository)],
    )..listen(groupCallFormViewModelProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(groupCallFormViewModelProvider.notifier)
        .save(data: {'title': 'New Session'});
    await tester.pumpAndSettle();

    final state = container.read(groupCallFormViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());
  });
}
