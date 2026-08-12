import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/ministries/data/repositories/ministries_repository_impl.dart';
import 'package:kingdom_platform/features/ministries/presentation/providers/ministries_filter_provider.dart';
import 'package:kingdom_platform/features/ministries/presentation/widgets/ministry_category_chips.dart';

import '../../fakes/fake_ministries_repository.dart';

void main() {
  testWidgets('shows "All" plus one chip per category, "All" selected by '
      'default', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ministriesRepositoryProvider.overrideWithValue(
            FakeMinistriesRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: MinistryCategoryChips()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text(testMinistryCategory.name), findsOneWidget);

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
          ministriesRepositoryProvider.overrideWithValue(
            FakeMinistriesRepository(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                capturedContext = context;
                return const MinistryCategoryChips();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(ChoiceChip, testMinistryCategory.name),
    );
    await tester.pumpAndSettle();

    final filterState = ProviderScope.containerOf(
      capturedContext,
    ).read(ministriesFilterProvider);
    expect(filterState.categoryId, testMinistryCategory.id);
  });
}
