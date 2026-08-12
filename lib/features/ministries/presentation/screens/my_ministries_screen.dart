import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/entities/ministry.dart';
import '../providers/my_ministries_provider.dart';
import '../widgets/ministry_card.dart';

/// The signed-in user's `approved` ministries — one list, mirrors
/// `events`'s `MyEventsScreen`.
class MyMinistriesScreen extends ConsumerWidget {
  const MyMinistriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMinistries = ref.watch(myMinistriesProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'My Ministries'),
      body: asyncMinistries.when(
        data: (ministries) {
          if (ministries.isEmpty) {
            return const _EmptyState(
              message: "You haven't joined any ministries yet.",
            );
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: ministries.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final Ministry ministry = ministries[index];
                return MinistryCard(
                  ministry: ministry,
                  onTap: () =>
                      context.push(AppRoutes.ministryDetail(ministry.id)),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load your ministries.",
          onRetry: () => ref.invalidate(myMinistriesProvider),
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
