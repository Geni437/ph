import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/ministry_category.dart';
import '../providers/ministries_filter_provider.dart';
import '../providers/ministry_categories_provider.dart';

/// "All" plus one chip per category, driving `ministriesFilterProvider`'s
/// `categoryId`. Renders nothing while there are no categories to filter
/// by, rather than showing an empty filter row.
class MinistryCategoryChips extends ConsumerWidget {
  const MinistryCategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<MinistryCategory> categories =
        ref.watch(ministryCategoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();

    final String? selectedCategoryId = ref.watch(
      ministriesFilterProvider.select((filter) => filter.categoryId),
    );

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (index == 0) {
            return ChoiceChip(
              label: const Text('All'),
              selected: selectedCategoryId == null,
              onSelected: (_) => ref
                  .read(ministriesFilterProvider.notifier)
                  .setCategory(null),
            );
          }
          final MinistryCategory category = categories[index - 1];
          return ChoiceChip(
            label: Text(category.name),
            selected: selectedCategoryId == category.id,
            onSelected: (_) => ref
                .read(ministriesFilterProvider.notifier)
                .setCategory(category.id),
          );
        },
      ),
    );
  }
}
