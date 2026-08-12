import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/ministries_filter_provider.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/ministries_provider.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  Future<ProviderContainer> buildSettledContainer(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: [
        ministriesRepositoryProvider.overrideWithValue(
          FakeMinistriesRepository(),
        ),
      ],
    )..listen(ministriesProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
    'with no filter applied, every fetched ministry passes through',
    (tester) async {
      final container = await buildSettledContainer(tester);

      expect(container.read(filteredMinistriesProvider), hasLength(2));

      container.dispose();
      await tester.pump();
    },
  );

  testWidgets('category filter narrows to ministries in that category', (
    tester,
  ) async {
    final container = await buildSettledContainer(tester);

    container
        .read(ministriesFilterProvider.notifier)
        .setCategory(testMinistryCategory.id);

    final filtered = container.read(filteredMinistriesProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testMinistry.id);

    container.dispose();
    await tester.pump();
  });

  testWidgets('search filter matches name or location', (tester) async {
    final container = await buildSettledContainer(tester);

    container
        .read(ministriesFilterProvider.notifier)
        .setSearchQuery('fellowship');

    final filtered = container.read(filteredMinistriesProvider);
    expect(filtered, hasLength(1));
    expect(filtered.single.id, testMinistry2.id);

    container.dispose();
    await tester.pump();
  });
}
