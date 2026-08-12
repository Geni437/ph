import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/habit_progress.dart';
import '../providers/growth_habits_provider.dart';
import '../providers/habit_progress_provider.dart';
import '../widgets/habit_tile.dart';

/// A single list of habit check-off tiles — no compose/submit screen
/// is needed this phase, since a member isn't creating content, just
/// checking off an existing catalog. The simplest screen shape in this
/// codebase to date.
class GrowthTrackerScreen extends ConsumerWidget {
  const GrowthTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHabits = ref.watch(growthHabitsProvider);
    final List<HabitProgress> progress = ref.watch(habitProgressProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Growth Tracker'),
      body: asyncHabits.when(
        data: (habits) {
          if (habits.isEmpty) {
            return const _EmptyState(
              message: 'No habits to track yet.',
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: progress.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  HabitTile(progress: progress[index]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your habits.",
          onRetry: () => ref.invalidate(growthHabitsProvider),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
