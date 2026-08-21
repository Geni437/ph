import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/call_request_cancel_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/my_call_requests_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets(
    'cancel invalidates myCallRequestsProvider for the signed-in requester',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [
          liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue(testPendingCallRequest.requesterId),
        ],
      )..listen(myCallRequestsProvider(testPendingCallRequest.requesterId), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getMyCallRequestsCallCount, 1);

      await container
          .read(
            callRequestCancelViewModelProvider(testPendingCallRequest.id).notifier,
          )
          .cancel();
      await tester.pumpAndSettle();

      expect(fakeRepository.cancelCallRequestCallCount, 1);
      expect(fakeRepository.getMyCallRequestsCallCount, 2);
    },
  );
}
