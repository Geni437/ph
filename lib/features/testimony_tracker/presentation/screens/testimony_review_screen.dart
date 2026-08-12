import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/community_testimony.dart';
import '../providers/testimonies_for_review_provider.dart';
import '../widgets/admin_testimony_tile.dart';

/// Admin-only in practice — RLS returns rows only where `is_public` is
/// true (see `TestimonyTrackerRepository.getTestimoniesForReview`).
class TestimonyReviewScreen extends ConsumerWidget {
  const TestimonyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTestimonies = ref.watch(testimoniesForReviewProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Review Testimonies'),
      body: asyncTestimonies.when(
        data: (testimonies) {
          if (testimonies.isEmpty) {
            return const _EmptyState(message: 'No testimonies to review.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: testimonies.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final CommunityTestimony testimony = testimonies[index];
                return AdminTestimonyTile(testimony: testimony);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load this list.",
          onRetry: () => ref.invalidate(testimoniesForReviewProvider),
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
