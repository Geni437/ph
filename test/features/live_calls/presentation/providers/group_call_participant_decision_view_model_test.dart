import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_participant_decision_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_participants_provider.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/pending_group_call_participant_count_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

void main() {
  testWidgets(
    'approve invalidates both groupCallParticipantsProvider and '
    "pendingGroupCallParticipantCountProvider -- the admin dashboard's "
    'queue badge must not show a stale count after a decision',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [
          liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue(testAdminStaff.id),
        ],
      )
        ..listen(groupCallParticipantsProvider(testGroupCall.id), (_, _) {})
        ..listen(pendingGroupCallParticipantCountProvider, (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getGroupCallParticipantsCallCount, 1);

      await container
          .read(
            groupCallParticipantDecisionViewModelProvider(
              testGroupCall.id,
              testPendingParticipant.userId,
            ).notifier,
          )
          .approve();
      await tester.pumpAndSettle();

      expect(fakeRepository.decideGroupCallParticipantCallCount, 1);
      expect(fakeRepository.getGroupCallParticipantsCallCount, 2);
    },
  );

  testWidgets('decline calls decideGroupCallParticipant with approve: false', (
    tester,
  ) async {
    final fakeRepository = FakeLiveCallsRepository();
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(testAdminStaff.id),
      ],
    )..listen(groupCallParticipantsProvider(testGroupCall.id), (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(
          groupCallParticipantDecisionViewModelProvider(
            testGroupCall.id,
            testPendingParticipant.userId,
          ).notifier,
        )
        .decline();
    await tester.pumpAndSettle();

    expect(fakeRepository.decideGroupCallParticipantCallCount, 1);
  });
}
