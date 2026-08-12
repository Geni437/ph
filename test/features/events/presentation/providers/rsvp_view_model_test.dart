import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/auth/presentation/providers/current_user_id_provider.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/domain/entities/event_rsvp.dart';
import 'package:kingdom_platform/features/events/presentation/providers/my_rsvp_provider.dart';
import 'package:kingdom_platform/features/events/presentation/providers/rsvp_view_model.dart';

import '../../fakes/fake_events_repository.dart';

void main() {
  testWidgets('setRsvp transitions AsyncLoading -> AsyncData and updates '
      'myRsvpProvider', (tester) async {
    final fakeRepository = FakeEventsRepository();
    final container = ProviderContainer(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(myRsvpProvider(testEvent.id), (_, _) {});
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();

    expect(container.read(myRsvpProvider(testEvent.id)).value, isNull);

    final future = container
        .read(rsvpViewModelProvider(testEvent.id).notifier)
        .setRsvp(status: RsvpStatus.going, guestCount: 2);

    expect(
      container.read(rsvpViewModelProvider(testEvent.id)),
      const AsyncLoading<void>(),
    );

    await future;
    await tester.pumpAndSettle();

    expect(
      container.read(rsvpViewModelProvider(testEvent.id)),
      const AsyncData<void>(null),
    );
    final rsvp = container.read(myRsvpProvider(testEvent.id)).value;
    expect(rsvp?.status, RsvpStatus.going);
    expect(rsvp?.guestCount, 2);
  });

  testWidgets('setRsvp transitions to AsyncError on failure', (tester) async {
    final fakeRepository = FakeEventsRepository(
      failureToReturn: const Failure.server(message: 'RSVP failed.'),
    );
    final container = ProviderContainer(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(fakeRepository),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    )..listen(rsvpViewModelProvider(testEvent.id), (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );

    await container
        .read(rsvpViewModelProvider(testEvent.id).notifier)
        .setRsvp(status: RsvpStatus.going, guestCount: 0);
    await tester.pumpAndSettle();

    final state = container.read(rsvpViewModelProvider(testEvent.id));
    expect(state.hasError, isTrue);
    expect(state.error, isA<ServerFailure>());

    container.dispose();
    await tester.pump();
  });
}
