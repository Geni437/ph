import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/testimony.dart';
import '../providers/my_testimonies_provider.dart';
import '../widgets/testimony_tile.dart';

/// The member's own testimony list — an "Add Testimony" action, and,
/// for an admin, a "Review Testimonies" entry point gated the same
/// `currentProfileProvider`-role-check way Phase 7/10's admin nav
/// entries were.
class MyTestimoniesScreen extends ConsumerWidget {
  const MyTestimoniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTestimonies = ref.watch(myTestimoniesProvider);
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;

    return Scaffold(
      appBar: PremiumAppBar(
        title: 'My Testimonies',
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Review Testimonies',
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => context.push(AppRoutes.testimonyReview),
            ),
          IconButton(
            tooltip: 'Add Testimony',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AppRoutes.newTestimony),
          ),
        ],
      ),
      body: asyncTestimonies.when(
        data: (testimonies) {
          if (testimonies.isEmpty) {
            return const _EmptyState(
              message: "You haven't shared a testimony yet.",
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: testimonies.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final Testimony testimony = testimonies[index];
                return TestimonyTile(
                  testimony: testimony,
                  onTap: () => context.push(
                    AppRoutes.testimony(testimony.id),
                    extra: testimony,
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your testimonies.",
          onRetry: () => ref.invalidate(myTestimoniesProvider),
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
