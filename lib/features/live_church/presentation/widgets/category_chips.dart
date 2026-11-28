import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/filter_chip_row.dart';
import '../../domain/entities/category.dart';
import '../providers/categories_provider.dart';
import '../providers/sermons_filter_provider.dart';

/// "All" plus one chip per category, driving `sermonsFilterProvider`'s
/// `categoryId`. Renders nothing while there are no categories to filter
/// by, rather than showing an empty filter row.
class CategoryChips extends ConsumerWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Category> categories =
        ref.watch(categoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();

    final String? selectedCategoryId = ref.watch(
      sermonsFilterProvider.select((filter) => filter.categoryId),
    );

    return FilterChipRow<String?>(
      options: [null, ...categories.map((c) => c.id)],
      selected: selectedCategoryId,
      onSelected: (categoryId) =>
          ref.read(sermonsFilterProvider.notifier).setCategory(categoryId),
      labelBuilder: (categoryId) => categoryId == null
          ? 'All'
          : categories.firstWhere((c) => c.id == categoryId).name,
    );
  }
}
