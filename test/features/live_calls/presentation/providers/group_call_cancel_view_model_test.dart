import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_cancel_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_detail_provider.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_calls_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets(
    'cancel invalidates both groupCallsProvider and groupCallDetailProvider '
    "-- an admin viewing a session's detail screen must see it flip to "
    'cancelled without a manual refresh',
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
          .read(groupCallCancelViewModelProvider(testGroupCall.id).notifier)
          .cancel();
      await tester.pumpAndSettle();

      expect(fakeRepository.cancelGroupCallCallCount, 1);
      expect(fakeRepository.getGroupCallsCallCount, 2);
      expect(fakeRepository.getGroupCallDetailCallCount, 2);
    },
  );
}
