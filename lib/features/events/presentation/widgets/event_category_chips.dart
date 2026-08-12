import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/event_category.dart';
import '../providers/event_categories_provider.dart';
import '../providers/events_filter_provider.dart';

/// "All" plus one chip per category, driving `eventsFilterProvider`'s
/// `categoryId`. Renders nothing while there are no categories to filter
/// by, rather than showing an empty filter row.
class EventCategoryChips extends ConsumerWidget {
  const EventCategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<EventCategory> categories =
        ref.watch(eventCategoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();

    final String? selectedCategoryId = ref.watch(
      eventsFilterProvider.select((filter) => filter.categoryId),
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
              onSelected: (_) =>
                  ref.read(eventsFilterProvider.notifier).setCategory(null),
            );
          }
          final EventCategory category = categories[index - 1];
          return ChoiceChip(
            label: Text(category.name),
            selected: selectedCategoryId == category.id,
            onSelected: (_) => ref
                .read(eventsFilterProvider.notifier)
                .setCategory(category.id),
          );
        },
      ),
    );
  }
}
