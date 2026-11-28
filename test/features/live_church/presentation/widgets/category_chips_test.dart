import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/core/theming/app_theme.dart';
import 'package:kingdom_platform/features/live_church/data/repositories/live_church_repository_impl.dart';
import 'package:kingdom_platform/features/live_church/presentation/providers/sermons_filter_provider.dart';
import 'package:kingdom_platform/features/live_church/presentation/widgets/category_chips.dart';

import '../../fakes/fake_live_church_repository.dart';

void main() {
  Widget wrap({required void Function(BuildContext) onBuilt}) {
    return ProviderScope(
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
              onBuilt(context);
              return const CategoryChips();
            },
          ),
        ),
      ),
    );
  }

  testWidgets('shows "All" plus one chip per category, "All" selected by '
      'default', (tester) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(wrap(onBuilt: (c) => capturedContext = c));
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text(testCategory.name), findsOneWidget);
    expect(
      ProviderScope.containerOf(capturedContext)
          .read(sermonsFilterProvider)
          .categoryId,
      isNull,
    );
  });

  testWidgets('selecting a category chip updates the filter state', (
    tester,
  ) async {
    late BuildContext capturedContext;
    await tester.pumpWidget(wrap(onBuilt: (c) => capturedContext = c));
    await tester.pumpAndSettle();

    await tester.tap(find.text(testCategory.name));
    await tester.pumpAndSettle();

    final filterState = ProviderScope.containerOf(
      capturedContext,
    ).read(sermonsFilterProvider);
    expect(filterState.categoryId, testCategory.id);
  });
}
