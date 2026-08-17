import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/staggered_fade_slide_in.dart';
import '../../domain/entities/community_testimony.dart';
import '../providers/public_testimonies_provider.dart';
import '../widgets/community_testimony_tile.dart';

/// The church-wide public feed — every authenticated member sees the
/// same list of approved public testimonies. This is what the
/// dashboard tile opens directly, since testimonies are public-first,
/// the mirror image of Dream Journal's private-first list. "My
/// Testimonies" (where a member shares one and manages their own) is
/// one tap away via the app bar action.
class PublicTestimoniesScreen extends ConsumerWidget {
  const PublicTestimoniesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTestimonies = ref.watch(publicTestimoniesProvider);

    return PremiumScaffold(
      title: 'Testimonies',
      actions: [
        IconButton(
          tooltip: 'My Testimonies',
          icon: const Icon(Icons.person_outline),
          onPressed: () => context.push(AppRoutes.myTestimonies),
        ),
      ],
      body: asyncTestimonies.when(
        data: (testimonies) {
          if (testimonies.isEmpty) {
            return const _EmptyState(
              message: 'No public testimonies yet.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(publicTestimoniesProvider.future),
            child: MaxWidthCenter(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: testimonies.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final CommunityTestimony testimony = testimonies[index];
                  return StaggeredFadeSlideIn(
                    index: index,
                    child: CommunityTestimonyTile(testimony: testimony),
                  );
                },
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load testimonies.",
          onRetry: () => ref.invalidate(publicTestimoniesProvider),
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
