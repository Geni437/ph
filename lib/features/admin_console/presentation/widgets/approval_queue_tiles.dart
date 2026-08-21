import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../dream_journal/presentation/providers/shared_entries_for_review_provider.dart';
import '../../../live_calls/domain/entities/call_request.dart';
import '../../../live_calls/presentation/providers/admin_call_requests_provider.dart';
import '../../../live_calls/presentation/providers/pending_group_call_participant_count_provider.dart';
import '../../../prayer_requests/presentation/providers/prayer_requests_for_review_provider.dart';
import '../../../prayer_wall/presentation/providers/wall_posts_provider.dart';
import '../../../testimony_tracker/presentation/providers/testimonies_for_review_provider.dart';
import '../providers/admin_overview_provider.dart';

/// One row per approval queue — shared between the Overview dashboard's
/// "Pending Approvals" section and the dedicated Approvals sub-list
/// screen, so the count logic for each queue lives in exactly one place.
class PrayerRequestsQueueRow extends ConsumerWidget {
  const PrayerRequestsQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(prayerRequestsForReviewProvider);
    return QueueRow(
      icon: Icons.volunteer_activism_outlined,
      label: 'Prayer Requests',
      route: AdminRoutes.approvalsPrayerRequests,
      countAsync: async.whenData((list) => list.length),
    );
  }
}

class PrayerWallQueueRow extends ConsumerWidget {
  const PrayerWallQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(wallPostsProvider);
    return QueueRow(
      icon: Icons.favorite_border,
      label: 'Prayer Wall',
      route: AdminRoutes.approvalsPrayerWall,
      countAsync: async.whenData((list) => list.length),
    );
  }
}

class DreamJournalQueueRow extends ConsumerWidget {
  const DreamJournalQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(sharedEntriesForReviewProvider);
    return QueueRow(
      icon: Icons.nightlight_outlined,
      label: 'Dream Journal',
      route: AdminRoutes.approvalsDreamJournal,
      countAsync: async.whenData((list) => list.length),
    );
  }
}

class TestimoniesQueueRow extends ConsumerWidget {
  const TestimoniesQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(testimoniesForReviewProvider);
    return QueueRow(
      icon: Icons.auto_stories_outlined,
      label: 'Testimonies Pending',
      route: AdminRoutes.approvalsTestimonies,
      countAsync: async.whenData(
        (list) => list.where((t) => !t.isApproved).length,
      ),
    );
  }
}

class MinistryMembershipQueueRow extends ConsumerWidget {
  const MinistryMembershipQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(pendingMembershipCountProvider);
    return QueueRow(
      icon: Icons.groups_outlined,
      label: 'Ministry Membership Pending',
      route: AdminRoutes.approvalsMinistries,
      countAsync: async,
    );
  }
}

class VideoCallsQueueRow extends ConsumerWidget {
  const VideoCallsQueueRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequests = ref.watch(adminCallRequestsProvider);
    final asyncGroupPending = ref.watch(pendingGroupCallParticipantCountProvider);
    final AsyncValue<int> combined = asyncRequests.isLoading || asyncGroupPending.isLoading
        ? const AsyncLoading<int>()
        : asyncRequests.hasError
        ? AsyncError<int>(asyncRequests.error!, asyncRequests.stackTrace!)
        : asyncGroupPending.hasError
        ? AsyncError<int>(asyncGroupPending.error!, asyncGroupPending.stackTrace!)
        : AsyncData<int>(
            asyncRequests.requireValue
                    .where((r) => r.status == CallRequestStatus.pending)
                    .length +
                asyncGroupPending.requireValue,
          );
    return QueueRow(
      icon: Icons.video_call_outlined,
      label: 'Live Call Requests',
      route: AdminRoutes.videoCalls,
      countAsync: combined,
    );
  }
}

class QueueRow extends StatelessWidget {
  const QueueRow({
    required this.icon,
    required this.label,
    required this.route,
    required this.countAsync,
    super.key,
  });

  final IconData icon;
  final String label;
  final String route;
  final AsyncValue<int> countAsync;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PremiumCard(
      onTap: () => context.push(route),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          countAsync.when(
            data: (count) => CountBadge(count: count),
            loading: () => const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (error, stackTrace) => const Text('—'),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (count == 0) {
      return Text(
        '0',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: scheme.onErrorContainer),
      ),
    );
  }
}
