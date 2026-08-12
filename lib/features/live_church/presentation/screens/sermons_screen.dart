import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/sermon.dart';
import '../providers/audio_player_view_model.dart';
import '../providers/categories_provider.dart';
import '../providers/sermons_filter_provider.dart';
import '../providers/sermons_provider.dart';
import '../state/sermons_filter_state.dart';
import '../widgets/category_chips.dart';
import '../widgets/continue_watching_row.dart';
import '../widgets/sermon_card.dart';

/// The main sermons hub: search + category chips, "Continue Watching," and
/// a Sermons/Podcasts tab over the same underlying sermon list.
class SermonsScreen extends ConsumerWidget {
  const SermonsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(sermonsProvider)
      ..invalidate(categoriesProvider);
    await Future.wait<void>([
      ref.read(sermonsProvider.future),
      ref.read(categoriesProvider.future),
    ]).catchError((_) => const <void>[]);
  }

  void _openSermon(BuildContext context, WidgetRef ref, Sermon sermon) {
    final SermonsTab tab = ref.read(sermonsFilterProvider).tab;
    if (tab == SermonsTab.podcasts && sermon.hasAudio) {
      unawaited(ref.read(audioPlayerViewModelProvider.notifier).play(sermon));
      return;
    }
    unawaited(context.push(AppRoutes.sermonDetail(sermon.id)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SermonsFilterState filter = ref.watch(sermonsFilterProvider);
    final asyncSermons = ref.watch(sermonsProvider);
    final List<Sermon> filteredSermons = ref.watch(filteredSermonsProvider);

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Sermons',
        actions: [
          IconButton(
            tooltip: 'My Sermons',
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () => context.push(AppRoutes.mySermons),
          ),
        ],
      ),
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
              hint: 'Search by title, speaker, or series',
              prefixIcon: Icons.search,
              onChanged: (value) =>
                  ref.read(sermonsFilterProvider.notifier).setSearchQuery(value),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: CategoryChips(),
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SegmentedButton<SermonsTab>(
              segments: const [
                ButtonSegment(
                  value: SermonsTab.sermons,
                  label: Text('Sermons'),
                  icon: Icon(Icons.play_circle_outline),
                ),
                ButtonSegment(
                  value: SermonsTab.podcasts,
                  label: Text('Podcasts'),
                  icon: Icon(Icons.headphones_outlined),
                ),
              ],
              selected: {filter.tab},
              onSelectionChanged: (selection) => ref
                  .read(sermonsFilterProvider.notifier)
                  .setTab(selection.first),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: asyncSermons.when(
              data: (_) => RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: MaxWidthCenter(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      ContinueWatchingRow(
                        onTapSermon: (sermonId) =>
                            context.push(AppRoutes.sermonDetail(sermonId)),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (filteredSermons.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xxl,
                          ),
                          child: Center(
                            child: Text(
                              'No sermons found.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        )
                      else
                        ...filteredSermons.map(
                          (sermon) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: SermonCard(
                              sermon: sermon,
                              onTap: () => _openSermon(context, ref, sermon),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _SermonsErrorState(
                onRetry: () => ref.invalidate(sermonsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SermonsErrorState extends StatelessWidget {
  const _SermonsErrorState({required this.onRetry});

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
              "Couldn't load sermons.",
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
