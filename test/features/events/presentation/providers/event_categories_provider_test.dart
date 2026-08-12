import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/error/failure.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/presentation/providers/event_categories_provider.dart';

import '../../../../support/settled.dart';
import '../../fakes/fake_events_repository.dart';

void main() {
  testWidgets('resolves to AsyncData with the repository categories', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(FakeEventsRepository()),
      ],
    );

    final state = await settled(tester, container, eventCategoriesProvider);

    expect(state.value, [testEventCategory]);
  });

  testWidgets('surfaces a repository Failure through AsyncValue.error', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(
          FakeEventsRepository(failureToReturn: const Failure.unexpected()),
        ),
      ],
    );

    final state = await settled(tester, container, eventCategoriesProvider);

    expect(state.hasError, isTrue);
    expect(state.error, isA<UnexpectedFailure>());
  });
}
