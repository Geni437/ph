import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/prayer_request.dart';
import '../providers/my_prayer_requests_provider.dart';
import '../widgets/prayer_request_tile.dart';

/// The signed-in user's own submitted requests — mirrors
/// `ministries`' `MyMinistriesScreen`. An anonymous submission never
/// appears here, since it was never linked back to this user in the
/// first place.
class MyPrayerRequestsScreen extends ConsumerWidget {
  const MyPrayerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequests = ref.watch(myPrayerRequestsProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'My Prayer Requests'),
      body: asyncRequests.when(
        data: (requests) {
          if (requests.isEmpty) {
            return const _EmptyState(
              message: "You haven't submitted a prayer request yet.",
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: requests.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final PrayerRequest request = requests[index];
                return PrayerRequestTile(request: request);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your prayer requests.",
          onRetry: () => ref.invalidate(myPrayerRequestsProvider),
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
