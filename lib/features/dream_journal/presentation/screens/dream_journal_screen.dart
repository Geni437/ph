import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/dream_entry.dart';
import '../providers/my_dream_entries_provider.dart';
import '../widgets/dream_entry_tile.dart';

/// The member's own dream list — an "Add Entry" action, and, for an
/// admin, a "Review Shared Dreams" entry point gated the same
/// `currentProfileProvider`-role-check way Phase 7's admin nav entry
/// was.
class DreamJournalScreen extends ConsumerWidget {
  const DreamJournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(myDreamEntriesProvider);
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;

    return PremiumScaffold(
      title: 'Dream Journal',
      actions: [
        if (isAdmin)
          IconButton(
            tooltip: 'Review Shared Dreams',
            icon: const Icon(Icons.forum_outlined),
            onPressed: () => context.push(AppRoutes.dreamJournalReview),
          ),
        IconButton(
          tooltip: 'Add Entry',
          icon: const Icon(Icons.add),
          onPressed: () => context.push(AppRoutes.newDreamEntry),
        ),
      ],
      body: asyncEntries.when(
        data: (entries) {
          if (entries.isEmpty) {
            return const _EmptyState(
              message: "You haven't recorded any dreams yet.",
            );
          }
          return MaxWidthCenter(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final DreamEntry entry = entries[index];
                return _TimelineRow(
                  isLast: index == entries.length - 1,
                  child: DreamEntryTile(
                    entry: entry,
                    onTap: () => context.push(
                      AppRoutes.dreamEntry(entry.id),
                      extra: entry,
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your dream journal.",
          onRetry: () => ref.invalidate(myDreamEntriesProvider),
        ),
      ),
    );
  }
}

/// A dot + connecting-line rail beside each entry, per the 2026-08-17
/// design-token handoff — [isLast] omits the trailing line segment so
/// the timeline doesn't dangle past the final entry.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.child, required this.isLast});

  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 9,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 1,
                          color: scheme.outlineVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: child),
          ],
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
