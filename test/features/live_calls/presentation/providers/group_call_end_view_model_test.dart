import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_detail_provider.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_end_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_calls_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets(
    'end invalidates both groupCallDetailProvider and groupCallsProvider',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [liveCallsRepositoryProvider.overrideWithValue(fakeRepository)],
      )
        ..listen(groupCallDetailProvider(testGroupCall.id), (_, _) {})
        ..listen(groupCallsProvider, (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getGroupCallDetailCallCount, 1);
      expect(fakeRepository.getGroupCallsCallCount, 1);

      await container
          .read(groupCallEndViewModelProvider(testGroupCall.id).notifier)
          .end();
      await tester.pumpAndSettle();

      expect(fakeRepository.endGroupCallCallCount, 1);
      expect(fakeRepository.getGroupCallDetailCallCount, 2);
      expect(fakeRepository.getGroupCallsCallCount, 2);
    },
  );
}
