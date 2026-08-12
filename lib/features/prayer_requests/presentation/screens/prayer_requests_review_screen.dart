import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/admin_prayer_request.dart';
import '../providers/prayer_requests_for_review_provider.dart';
import '../widgets/admin_prayer_request_tile.dart';

/// Admin/leader-only in practice — RLS returns rows scoped to the
/// caller (see `PrayerRequestsRepository.getPrayerRequestsForReview`).
/// A single list rather than status tabs, since three statuses don't
/// split as cleanly as Ministries' two (`MinistryMembersScreen`).
class PrayerRequestsReviewScreen extends ConsumerWidget {
  const PrayerRequestsReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequests = ref.watch(prayerRequestsForReviewProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Review Requests'),
      body: asyncRequests.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const _EmptyState(message: 'No prayer requests to review.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: requests.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final AdminPrayerRequest request = requests[index];
                return AdminPrayerRequestTile(request: request);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load this list.",
          onRetry: () => ref.invalidate(prayerRequestsForReviewProvider),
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
