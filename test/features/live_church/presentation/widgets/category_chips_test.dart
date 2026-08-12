import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermons_filter_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/widgets/category_chips.dart';

import '../../fakes/fake_live_church_repository.dart';

void main() {
  Widget wrap() {
    return ProviderScope(
      overrides: [
        liveChurchRepositoryProvider.overrideWithValue(
          FakeLiveChurchRepository(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: CategoryChips()),
      ),
    );
  }

  testWidgets('shows "All" plus one chip per category, "All" selected by '
      'default', (tester) async {
    await tester.pumpWidget(wrap());
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text(testCategory.name), findsOneWidget);

    final ChoiceChip allChip = tester.widget(
      find.widgetWithText(ChoiceChip, 'All'),
    );
    expect(allChip.selected, isTrue);
  });

  testWidgets('selecting a category chip updates the filter state', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          liveChurchRepositoryProvider.overrideWithValue(
            FakeLiveChurchRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                capturedContext = context;
                return const CategoryChips();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, testCategory.name));
    await tester.pumpAndSettle();

    final filterState = ProviderScope.containerOf(
      capturedContext,
    ).read(sermonsFilterProvider);
    expect(filterState.categoryId, testCategory.id);

    final ChoiceChip categoryChip = tester.widget(
      find.widgetWithText(ChoiceChip, testCategory.name),
    );
    expect(categoryChip.selected, isTrue);
  });
}
