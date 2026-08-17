import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../domain/entities/ministry.dart';
import '../providers/ministry_detail_provider.dart';
import '../widgets/membership_button.dart';

class MinistryDetailScreen extends ConsumerWidget {
  const MinistryDetailScreen({required this.ministryId, super.key});

  final String ministryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMinistry = ref.watch(ministryDetailProvider(ministryId));
    final Ministry? ministry = asyncMinistry.value;

    return PremiumScaffold(
      title: ministry?.name ?? 'Ministry',
      body: asyncMinistry.when(
        data: (data) => _MinistryDetailBody(ministry: data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(
              "Couldn't load this ministry.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }
}

class _MinistryDetailBody extends ConsumerWidget {
  const _MinistryDetailBody({required this.ministry});

  final Ministry ministry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String currentUserId = ref.watch(currentUserIdProvider);
    final bool isLeader = currentUserId == ministry.leaderId;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ministry.imageUrl != null)
              Hero(
                tag: 'ministry-thumb-${ministry.id}',
                child: ClipRRect(
                  borderRadius: AppRadii.lgRadius,
                  child: CachedNetworkImage(
                    imageUrl: ministry.imageUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const SizedBox(
                      width: double.infinity,
                      height: 180,
                    ),
                    errorWidget: (context, url, error) =>
                        const SizedBox.shrink(),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(ministry.name, style: textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            if (ministry.meetingSchedule != null)
              _DetailRow(
                icon: Icons.schedule_outlined,
                text: ministry.meetingSchedule!,
              ),
            if (ministry.location != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _DetailRow(
                icon: Icons.location_on_outlined,
                text: ministry.location!,
              ),
            ],
            if (ministry.leaderName != null) ...[
              const SizedBox(height: AppSpacing.xs),
              _DetailRow(
                icon: Icons.person_outline,
                text: 'Led by ${ministry.leaderName}',
              ),
            ],
            if (ministry.categoryName != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Chip(label: Text(ministry.categoryName!)),
            ],
            if (ministry.description != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(ministry.description!, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.xxl),
            MembershipButton(ministryId: ministry.id),
            if (isLeader) ...[
              const SizedBox(height: AppSpacing.md),
              PremiumButton(
                label: 'Manage Members',
                variant: PremiumButtonVariant.tertiary,
                onPressed: () =>
                    context.push(AppRoutes.ministryMembers(ministry.id)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
