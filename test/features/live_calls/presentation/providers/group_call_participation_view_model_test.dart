import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/domain/entities/group_call_participant.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/group_call_participation_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/my_group_participation_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

const String _memberId = 'member-2';

void main() {
  testWidgets(
    'joinOrRequest on a private session lands on pending and passes '
    'isOpenSession: false through to the repository',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [
          liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue(_memberId),
        ],
      )..listen(myGroupParticipationProvider(testGroupCall.id, _memberId), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(testGroupCall.isOpen, isFalse);

      await container
          .read(
            groupCallParticipationViewModelProvider(testGroupCall.id).notifier,
          )
          .joinOrRequest(testGroupCall);
      await tester.pumpAndSettle();

      expect(fakeRepository.joinOrRequestGroupCallCallCount, 1);
      final participation = await container.read(
        myGroupParticipationProvider(testGroupCall.id, _memberId).future,
      );
      expect(participation?.status, GroupCallParticipantStatus.pending);
    },
  );

  testWidgets(
    'joinOrRequest on an open session lands on approved',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final openGroupCall = testGroupCall.copyWith(isOpen: true);
      final container = ProviderContainer(
        overrides: [
          liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue(_memberId),
        ],
      )..listen(myGroupParticipationProvider(testGroupCall.id, _memberId), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      await container
          .read(
            groupCallParticipationViewModelProvider(testGroupCall.id).notifier,
          )
          .joinOrRequest(openGroupCall);
      await tester.pumpAndSettle();

      final participation = await container.read(
        myGroupParticipationProvider(testGroupCall.id, _memberId).future,
      );
      expect(participation?.status, GroupCallParticipantStatus.approved);
    },
  );

  testWidgets('leave invalidates myGroupParticipationProvider', (tester) async {
    final fakeRepository = FakeLiveCallsRepository()
      ..myParticipationToReturn = const GroupCallParticipant(
        userId: _memberId,
        displayName: 'You',
        status: GroupCallParticipantStatus.approved,
      );
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(_memberId),
      ],
    )..listen(myGroupParticipationProvider(testGroupCall.id, _memberId), (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    await container
        .read(groupCallParticipationViewModelProvider(testGroupCall.id).notifier)
        .leave();
    await tester.pumpAndSettle();

    expect(fakeRepository.leaveGroupCallCallCount, 1);
    final participation = await container.read(
      myGroupParticipationProvider(testGroupCall.id, _memberId).future,
    );
    expect(participation, isNull);
  });
}
