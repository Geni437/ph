import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/live_calls/data/repositories/live_calls_repository_impl.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/call_request_form_view_model.dart';
import 'package:kingdom_platform/features/live_calls/presentation/providers/my_call_requests_provider.dart';

import '../../fakes/fake_live_calls_repository.dart';

const String _requesterId = 'member-1';

void main() {
  testWidgets(
    'submit invalidates myCallRequestsProvider for the requester',
    (tester) async {
      final fakeRepository = FakeLiveCallsRepository();
      final container = ProviderContainer(
        overrides: [
          liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
          currentUserIdProvider.overrideWithValue(_requesterId),
        ],
      )..listen(myCallRequestsProvider(_requesterId), (_, _) {});
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const SizedBox()),
      );
      await tester.pumpAndSettle();

      expect(fakeRepository.getMyCallRequestsCallCount, 1);

      await container
          .read(callRequestFormViewModelProvider.notifier)
          .submit(preferredTime: DateTime(2026, 9, 1, 10), reason: 'Need prayer.');
      await tester.pumpAndSettle();

      expect(fakeRepository.requestCallCallCount, 1);
      expect(fakeRepository.getMyCallRequestsCallCount, 2);
    },
  );

  testWidgets('submit transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeLiveCallsRepository(
      failureToReturn: const Failure.server(message: 'Request failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        liveCallsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue(_requesterId),
      ],
    )..listen(callRequestFormViewModelProvider, (_, _) {});
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(callRequestFormViewModelProvider.notifier)
        .submit(preferredTime: DateTime(2026, 9, 1, 10), reason: 'Need prayer.');
    await tester.pumpAndSettle();

    final state = container.read(callRequestFormViewModelProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());
  });
}
