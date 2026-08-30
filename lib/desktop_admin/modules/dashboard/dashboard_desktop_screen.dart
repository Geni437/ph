import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../features/admin_console/presentation/providers/admin_announcements_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_events_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_overview_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_sermons_provider.dart';
import '../../../features/admin_console/presentation/screens/admin_home_screen.dart';
import '../../../features/admin_console/presentation/widgets/approval_queue_tiles.dart';
import '../../../features/church_hub/domain/entities/announcement.dart';
import '../../../features/events/domain/entities/event.dart';
import '../../../features/giving/domain/entities/admin_gift.dart';
import '../../../features/giving/domain/entities/gift.dart';
import '../../../features/giving/presentation/providers/all_gifts_provider.dart';
import '../../../features/giving/presentation/utils/currency_formatting.dart';
import '../../../features/live_church/domain/entities/sermon.dart';
import '../../../features/profile/domain/entities/profile.dart';
import '../../../features/profile/presentation/providers/current_profile_provider.dart';

/// The real desktop dashboard — the same underlying overview/content
/// providers `AdminHomeScreen` uses on mobile (so the two never drift),
/// laid out for width instead of a single scrolling `ListView`: a wide
/// stat grid plus a side-by-side pending-approvals panel, both visible
/// without scrolling on a typical desktop window.
class DashboardDesktopScreen extends ConsumerWidget {
  const DashboardDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(currentProfileProvider);

    return asyncProfile.when(
      data: (profile) {
        if (profile.role != UserRole.admin) {
          return const AdminAccessDeniedView();
        }
        return const _DashboardBody();
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => const AdminAccessDeniedView(),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Overview', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          const Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              _TotalUsersTile(),
              _NewUsersTile(),
              _GivingThisMonthTile(),
              _UpcomingEventsTile(),
              _SermonsThisMonthTile(),
              _ActiveAnnouncementsTile(),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'Pending Approvals',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          const SizedBox(
            width: 480,
            child: Column(
              children: [
                PrayerRequestsQueueRow(),
                SizedBox(height: AppSpacing.xs),
                PrayerWallQueueRow(),
                SizedBox(height: AppSpacing.xs),
                DreamJournalQueueRow(),
                SizedBox(height: AppSpacing.xs),
                TestimoniesQueueRow(),
                SizedBox(height: AppSpacing.xs),
                MinistryMembershipQueueRow(),
                SizedBox(height: AppSpacing.xs),
                VideoCallsQueueRow(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 200,
      child: PremiumCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: AppSpacing.sm),
            DefaultTextStyle(
              style: textTheme.headlineSmall ?? const TextStyle(),
              child: value,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatValueText<T> extends StatelessWidget {
  const _StatValueText({required this.asyncValue, required this.builder});

  final AsyncValue<T> asyncValue;
  final String Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return Text(
      asyncValue.when(
        data: builder,
        loading: () => '…',
        error: (error, stackTrace) => '—',
      ),
    );
  }
}

class _TotalUsersTile extends ConsumerWidget {
  const _TotalUsersTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.people_outline,
      label: 'Total Members',
      value: _StatValueText<int>(
        asyncValue: ref.watch(totalUserCountProvider),
        builder: (count) => '$count',
      ),
    );
  }
}

class _NewUsersTile extends ConsumerWidget {
  const _NewUsersTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.person_add_alt_outlined,
      label: 'New This Week',
      value: _StatValueText<int>(
        asyncValue: ref.watch(newUserCountProvider),
        builder: (count) => '$count',
      ),
    );
  }
}

class _GivingThisMonthTile extends ConsumerWidget {
  const _GivingThisMonthTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.payments_outlined,
      label: 'Giving This Month',
      value: _StatValueText<List<AdminGift>>(
        asyncValue: ref.watch(allGiftsProvider),
        builder: (gifts) {
          final now = DateTime.now();
          final int totalCents = gifts
              .where(
                (g) =>
                    g.status == GiftStatus.succeeded &&
                    g.createdAt.year == now.year &&
                    g.createdAt.month == now.month,
              )
              .fold(0, (sum, g) => sum + g.amountCents);
          return formatAmountCents(totalCents);
        },
      ),
    );
  }
}

class _UpcomingEventsTile extends ConsumerWidget {
  const _UpcomingEventsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.event_outlined,
      label: 'Upcoming Events',
      value: _StatValueText<List<Event>>(
        asyncValue: ref.watch(adminEventsProvider),
        builder: (events) {
          final now = DateTime.now();
          final count = events.where((e) => e.startsAt.isAfter(now)).length;
          return '$count';
        },
      ),
    );
  }
}

class _SermonsThisMonthTile extends ConsumerWidget {
  const _SermonsThisMonthTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.play_circle_outline,
      label: 'Sermons This Month',
      value: _StatValueText<List<Sermon>>(
        asyncValue: ref.watch(adminSermonsProvider),
        builder: (sermons) {
          final now = DateTime.now();
          final count = sermons
              .where(
                (s) =>
                    s.publishedAt.year == now.year &&
                    s.publishedAt.month == now.month,
              )
              .length;
          return '$count';
        },
      ),
    );
  }
}

class _ActiveAnnouncementsTile extends ConsumerWidget {
  const _ActiveAnnouncementsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatTile(
      icon: Icons.campaign_outlined,
      label: 'Active Announcements',
      value: _StatValueText<List<Announcement>>(
        asyncValue: ref.watch(adminAnnouncementsProvider),
        builder: (announcements) {
          final now = DateTime.now();
          final count = announcements
              .where((a) => a.expiresAt == null || a.expiresAt!.isAfter(now))
              .length;
          return '$count';
        },
      ),
    );
  }
}
