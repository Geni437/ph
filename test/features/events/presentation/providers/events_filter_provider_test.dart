import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/events/data/repositories/events_repository_impl.dart';
import 'package:kingdom_platform/features/events/presentation/providers/events_filter_provider.dart';
import 'package:kingdom_platform/features/events/presentation/providers/events_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_events_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> buildSettledContainer(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        eventsRepositoryProvider.overrideWithValue(FakeEventsRepository()),
      ],
    )..listen(eventsProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('with no filter applied, every fetched event passes through', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    expect(container.read(filteredEventsProvider), hasLength(2));

    container.dispose();
    await tester.pump();
  });

  testWidgets('category filter narrows to events in that category', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    container
        .read(eventsFilterProvider.notifier)
        .setCategory(testEventCategory.id);

    final filtered = container.read(filteredEventsProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testEvent.id);

    container.dispose();
    await tester.pump();
  });

  testWidgets('search filter matches title or location', (tester) async {
    final container = await buildSettledContainer(tester);

    container.read(eventsFilterProvider.notifier).setSearchQuery('potluck');

    final filtered = container.read(filteredEventsProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testEvent2.id);

    container.dispose();
    await tester.pump();
  });
}
