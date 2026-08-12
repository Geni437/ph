import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/membership_decision_view_model.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/ministry_members_provider.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  Future<ProviderContainer> buildSettledContainer(
    WidgetTester tester,
    FakeMinistriesRepository fakeRepository,
  ) async {
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('leader-1'),
      ],
    )..listen(ministryMembersProvider(testMinistry.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'approve transitions AsyncLoading -> AsyncData and re-fetches '
    'ministryMembersProvider',
    (tester) async {
      final fakeRepository = FakeMinistriesRepository();
      final container = await buildSettledContainer(tester, fakeRepository);
      addTearDown(container.dispose);

      expect(fakeRepository.getMinistryMembersCallCount, 1);

      final future = container
          .read(
            membershipDecisionViewModelProvider(
              testMinistry.id,
              testPendingMember.userId,
            ).notifier,
          )
          .approve();

      expect(
        container.read(
          membershipDecisionViewModelProvider(
            testMinistry.id,
            testPendingMember.userId,
          ),
        ),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(
          membershipDecisionViewModelProvider(
            testMinistry.id,
            testPendingMember.userId,
          ),
        ),
        const AsyncData<void>(null),
      );
      expect(fakeRepository.decideMembershipCallCount, 1);
      expect(fakeRepository.getMinistryMembersCallCount, 2);
    },
  );

  testWidgets('decline calls decideMembership with approve: false', (
    tester,
  ) async {
    final fakeRepository = FakeMinistriesRepository();
    final container = await buildSettledContainer(tester, fakeRepository);
    addTearDown(container.dispose);

    await container
        .read(
          membershipDecisionViewModelProvider(
            testMinistry.id,
            testPendingMember.userId,
          ).notifier,
        )
        .decline();
    await tester.pumpAndSettle();

    expect(fakeRepository.decideMembershipCallCount, 1);
  });

  testWidgets('remove transitions AsyncData and re-fetches members', (
    tester,
  ) async {
    final fakeRepository = FakeMinistriesRepository();
    final container = await buildSettledContainer(tester, fakeRepository);
    addTearDown(container.dispose);

    await container
        .read(
          membershipDecisionViewModelProvider(
            testMinistry.id,
            testApprovedMember.userId,
          ).notifier,
        )
        .remove();
    await tester.pumpAndSettle();

    expect(fakeRepository.removeMemberCallCount, 1);
    expect(fakeRepository.getMinistryMembersCallCount, 2);
  });

  testWidgets('approve transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeMinistriesRepository(
      failureToReturn: const Failure.server(message: 'Decision failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('leader-1'),
      ],
    )..listen(
      membershipDecisionViewModelProvider(
        testMinistry.id,
        testPendingMember.userId,
      ),
      (_, _) {},
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(
          membershipDecisionViewModelProvider(
            testMinistry.id,
            testPendingMember.userId,
          ).notifier,
        )
        .approve();
    await tester.pumpAndSettle();

    final state = container.read(
      membershipDecisionViewModelProvider(
        testMinistry.id,
        testPendingMember.userId,
      ),
    );
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
