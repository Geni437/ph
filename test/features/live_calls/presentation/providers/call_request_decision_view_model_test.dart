import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/admin_call_requests_provider.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/call_request_decision_view_model.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets('approve invalidates adminCallRequestsProvider', (tester) async {
    final fakeRepository = FakeLiveCallsRepository();
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(testAdminStaff.id),
      ],
    )..listen(adminCallRequestsProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    expect(fakeRepository.getAdminCallRequestsCallCount, 1);

    await container
        .read(
          callRequestDecisionViewModelProvider(testPendingCallRequest.id).notifier,
        )
        .approve(assignedAdminId: testAdminStaff.id);
    await tester.pumpAndSettle();

    expect(fakeRepository.decideCallRequestCallCount, 1);
    expect(fakeRepository.getAdminCallRequestsCallCount, 2);
  });

  testWidgets('reschedule calls rescheduleCallRequest', (tester) async {
    final fakeRepository = FakeLiveCallsRepository();
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(testAdminStaff.id),
      ],
    )..listen(adminCallRequestsProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(
          callRequestDecisionViewModelProvider(testApprovedCallRequest.id).notifier,
        )
        .reschedule(DateTime(2026, 9, 5, 10));
    await tester.pumpAndSettle();

    expect(fakeRepository.rescheduleCallRequestCallCount, 1);
  });

  testWidgets('assign calls assignCallRequest', (tester) async {
    final fakeRepository = FakeLiveCallsRepository();
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(testAdminStaff.id),
      ],
    )..listen(adminCallRequestsProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(
          callRequestDecisionViewModelProvider(testApprovedCallRequest.id).notifier,
        )
        .assign('another-admin');
    await tester.pumpAndSettle();

    expect(fakeRepository.assignCallRequestCallCount, 1);
  });
}
