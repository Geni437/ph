import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/admin_dream_entry.dart';
import '../providers/shared_entries_for_review_provider.dart';
import '../widgets/admin_dream_entry_tile.dart';

/// Admin-only in practice — RLS returns rows only where `is_shared` is
/// true (see `DreamJournalRepository.getSharedEntriesForReview`).
class DreamReviewScreen extends ConsumerWidget {
  const DreamReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncEntries = ref.watch(sharedEntriesForReviewProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Review Shared Dreams'),
      body: asyncEntries.when(
        data: (entries) {
          if (entries.isEmpty) {
            return const _EmptyState(message: 'No shared dreams to review.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: entries.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final AdminDreamEntry entry = entries[index];
                return AdminDreamEntryTile(entry: entry);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load this list.",
          onRetry: () => ref.invalidate(sharedEntriesForReviewProvider),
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
