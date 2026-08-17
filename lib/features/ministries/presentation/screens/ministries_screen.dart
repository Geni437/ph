import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../../core/widgets/staggered_fade_slide_in.dart';
import '../../domain/entities/ministry.dart';
import '../providers/ministries_filter_provider.dart';
import '../providers/ministries_provider.dart';
import '../providers/ministry_categories_provider.dart';
import '../widgets/ministry_card.dart';
import '../widgets/ministry_category_chips.dart';

/// The main ministries hub: search + category chips + the ministry
/// directory. Mirrors `events`'s `EventsScreen` shape.
class MinistriesScreen extends ConsumerWidget {
  const MinistriesScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(ministriesProvider)
      ..invalidate(ministryCategoriesProvider);
    await Future.wait<void>([
      ref.read(ministriesProvider.future),
      ref.read(ministryCategoriesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMinistries = ref.watch(ministriesProvider);
    final List<Ministry> filteredMinistries = ref.watch(
      filteredMinistriesProvider,
    );

    return PremiumScaffold(
      title: 'Ministries',
      actions: [
        IconButton(
          tooltip: 'My Ministries',
          icon: const Icon(Icons.groups_2_outlined),
          onPressed: () => context.push(AppRoutes.myMinistries),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: PremiumTextField(
              label: 'Search',
              hint: 'Search by name or location',
              prefixIcon: Icons.search,
              onChanged: (value) => ref
                  .read(ministriesFilterProvider.notifier)
                  .setSearchQuery(value),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: MinistryCategoryChips(),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncMinistries.when(
              data: (_) => RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: MaxWidthCenter(
                  child: filteredMinistries.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.xxl,
                              ),
                              child: Center(
                                child: Text('No ministries found.'),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: filteredMinistries.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final Ministry ministry = filteredMinistries[index];
                            return StaggeredFadeSlideIn(
                              index: index,
                              child: MinistryCard(
                                ministry: ministry,
                                heroTag: 'ministry-thumb-${ministry.id}',
                                onTap: () => context.push(
                                  AppRoutes.ministryDetail(ministry.id),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _MinistriesErrorState(
                onRetry: () => ref.invalidate(ministriesProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MinistriesErrorState extends StatelessWidget {
  const _MinistriesErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: scheme.error),
            const SizedBox(height: AppSpacing.md),
            Text(
              "Couldn't load ministries.",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
