import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/domain/entities/ministry_membership.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/membership_view_model.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/my_membership_provider.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/my_ministries_provider.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  testWidgets(
    'requestToJoin transitions AsyncLoading -> AsyncData and updates '
    'myMembershipProvider to pending',
    (tester) async {
      final fakeRepository = FakeMinistriesRepository();
      final container = ProviderContainer(
        overrides: [
          ministriesRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )..listen(myMembershipProvider(testMinistry.id), (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(myMembershipProvider(testMinistry.id)).value, isNull);

      final future = container
          .read(membershipViewModelProvider(testMinistry.id).notifier)
          .requestToJoin();

      expect(
        container.read(membershipViewModelProvider(testMinistry.id)),
        const AsyncLoading<void>(),
      );

      await future;
      await tester.pumpAndSettle();

      expect(
        container.read(membershipViewModelProvider(testMinistry.id)),
        const AsyncData<void>(null),
      );
      final membership = container
          .read(myMembershipProvider(testMinistry.id))
          .value;
      expect(membership?.status, MembershipStatus.pending);
    },
  );

  testWidgets(
    'leave transitions to AsyncData and clears myMembershipProvider and '
    'myMinistriesProvider',
    (tester) async {
      final fakeRepository = FakeMinistriesRepository();
      fakeRepository.memberships[testMinistry.id] = MinistryMembership(
        ministryId: testMinistry.id,
        status: MembershipStatus.approved,
      );
      final container = ProviderContainer(
        overrides: [
          ministriesRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      )
        ..listen(myMembershipProvider(testMinistry.id), (_, _) {})
        ..listen(myMinistriesProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const SizedBox(),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(myMinistriesProvider).value, [testMinistry]);

      await container
          .read(membershipViewModelProvider(testMinistry.id).notifier)
          .leave();
      await tester.pumpAndSettle();

      expect(
        container.read(myMembershipProvider(testMinistry.id)).value,
        isNull,
      );
      expect(container.read(myMinistriesProvider).value, isEmpty);
    },
  );

  testWidgets('requestToJoin transitions to AsyncError on failure', (
    tester,
  ) async {
    final fakeRepository = FakeMinistriesRepository(
      failureToReturn: const Failure.server(message: 'Request failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(membershipViewModelProvider(testMinistry.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(membershipViewModelProvider(testMinistry.id).notifier)
        .requestToJoin();
    await tester.pumpAndSettle();

    final state = container.read(membershipViewModelProvider(testMinistry.id));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
