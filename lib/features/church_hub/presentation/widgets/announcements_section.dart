import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcements_provider.dart';
import 'dashboard_async_section.dart';

class AnnouncementsSection extends ConsumerWidget {
  const AnnouncementsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(announcementsProvider);
    return DashboardAsyncSection<List<Announcement>>(
      value: asyncValue,
      onRetry: () => ref.invalidate(announcementsProvider),
      builder: (context, announcements) {
        if (announcements.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Announcements', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            ...announcements.map(
              (announcement) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _AnnouncementTile(announcement: announcement),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return PremiumCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (announcement.isPinned) ...[
            Icon(Icons.push_pin, size: 16, color: scheme.tertiary),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(announcement.title, style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  announcement.body,
                  style: textTheme.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (announcement.imageUrl != null) ...[
            const SizedBox(width: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadii.smRadius,
              child: CachedNetworkImage(
                imageUrl: announcement.imageUrl!,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    const SizedBox(width: 48, height: 48),
                errorWidget: (context, url, error) =>
                    const SizedBox(width: 48, height: 48),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
