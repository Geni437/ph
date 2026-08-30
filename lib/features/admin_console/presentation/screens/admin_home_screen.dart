import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../church_hub/domain/entities/announcement.dart';
import '../../../events/domain/entities/event.dart';
import '../../../giving/domain/entities/admin_gift.dart';
import '../../../giving/domain/entities/gift.dart';
import '../../../giving/presentation/providers/all_gifts_provider.dart';
import '../../../giving/presentation/utils/currency_formatting.dart';
import '../../../live_church/domain/entities/sermon.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../providers/admin_announcements_provider.dart';
import '../providers/admin_events_provider.dart';
import '../providers/admin_live_stream_provider.dart';
import '../providers/admin_overview_provider.dart';
import '../providers/admin_sermons_provider.dart';
import '../widgets/approval_queue_tiles.dart';

/// The admin app's home route (`/`) — the only route a non-admin who
/// successfully authenticates can ever land on (`adminRouter`'s
/// `redirect` bounces every other admin route back here), and the
/// place that access is actually adjudicated: shows the access-denied
/// view below rather than any admin content. There is no member
/// dashboard to fall back to in this app, so a non-admin stays here
/// with a manual sign-out action rather than being redirected anywhere
/// else.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthStatus authStatus =
        ref.watch(authStateChangesProvider).value ?? const AuthStatus.unknown();

    if (authStatus is! AuthStatusAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final asyncProfile = ref.watch(currentProfileProvider);

    return asyncProfile.when(
      data: (profile) {
        if (profile.role != UserRole.admin) {
          return const AdminAccessDeniedView();
        }
        return const _AdminOverviewScreen();
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stackTrace) => const AdminAccessDeniedView(),
    );
  }
}

/// Shown to a merely-authenticated, non-admin session — on mobile this is
/// `AdminHomeScreen`'s whole body; the Windows desktop shell shows the
/// same view in place of its dashboard for the same reason (see
/// `adminRouteRedirect`'s doc comment).
class AdminAccessDeniedView extends ConsumerWidget {
  const AdminAccessDeniedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Admin access only',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'This account is not an administrator. Sign in with an admin '
                'account to continue.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dashboard the admin lands on — stat cards + pending-approval
/// counts + at-a-glance content status, with a `Drawer` for reaching
/// every other section instead of this screen itself listing them all.
class _AdminOverviewScreen extends StatelessWidget {
  const _AdminOverviewScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PremiumAppBar(
        title: 'Awaken Admin',
        // `PremiumAppBar` is a bespoke widget, not built on `AppBar` —
        // unlike the stock widget it doesn't auto-insert a drawer
        // toggle just because a `drawer:` is present, so this screen
        // has to supply one itself.
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Menu',
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) => IconButton(
              tooltip: 'Sign Out',
              icon: const Icon(Icons.logout),
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ),
        ],
      ),
      drawer: const _AdminDrawer(),
      body: MaxWidthCenter(
        child: ListView(
          key: const Key('adminOverviewBody'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: const [
            _SectionLabel('Overview'),
            SizedBox(height: AppSpacing.sm),
            _StatGrid(),
            SizedBox(height: AppSpacing.xl),
            _SectionLabel('Pending Approvals'),
            SizedBox(height: AppSpacing.sm),
            _ApprovalQueueList(),
            SizedBox(height: AppSpacing.xl),
            _SectionLabel('At a Glance'),
            SizedBox(height: AppSpacing.sm),
            _AtAGlanceList(),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _TotalUsersCard(),
        _NewUsersCard(),
        _GivingThisMonthCard(),
        _UpcomingEventsCard(),
        _SermonsThisMonthCard(),
        _ActiveAnnouncementsCard(),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 160,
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

/// Shows `…` while loading and `—` on error, rather than a spinner per
/// card — a failed stat shouldn't block the rest of the dashboard.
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

class _TotalUsersCard extends ConsumerWidget {
  const _TotalUsersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
      icon: Icons.people_outline,
      label: 'Total Members',
      value: _StatValueText<int>(
        asyncValue: ref.watch(totalUserCountProvider),
        builder: (count) => '$count',
      ),
    );
  }
}

class _NewUsersCard extends ConsumerWidget {
  const _NewUsersCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
      icon: Icons.person_add_alt_outlined,
      label: 'New This Week',
      value: _StatValueText<int>(
        asyncValue: ref.watch(newUserCountProvider),
        builder: (count) => '$count',
      ),
    );
  }
}

class _GivingThisMonthCard extends ConsumerWidget {
  const _GivingThisMonthCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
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

class _UpcomingEventsCard extends ConsumerWidget {
  const _UpcomingEventsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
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

class _SermonsThisMonthCard extends ConsumerWidget {
  const _SermonsThisMonthCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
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

class _ActiveAnnouncementsCard extends ConsumerWidget {
  const _ActiveAnnouncementsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _StatCard(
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

class _ApprovalQueueList extends StatelessWidget {
  const _ApprovalQueueList();

  @override
  Widget build(BuildContext context) {
    return const Column(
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
    );
  }
}

class _AtAGlanceList extends StatelessWidget {
  const _AtAGlanceList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _LiveStatusCard(),
        SizedBox(height: AppSpacing.xs),
        _FeaturedSermonCard(),
        SizedBox(height: AppSpacing.xs),
        _PinnedAnnouncementsCard(),
      ],
    );
  }
}

class _LiveStatusCard extends ConsumerWidget {
  const _LiveStatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final async = ref.watch(adminLiveStreamStatusProvider);
    return PremiumCard(
      onTap: () => context.push(AdminRoutes.liveStream),
      child: Row(
        children: [
          Icon(Icons.live_tv_outlined, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Text('Live Stream')),
          async.when(
            data: (status) => Text(
              status.isLive ? 'LIVE NOW' : 'Offline',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: status.isLive ? scheme.error : scheme.onSurfaceVariant,
                fontWeight: status.isLive ? FontWeight.bold : null,
              ),
            ),
            loading: () => const Text('…'),
            error: (error, stackTrace) => const Text('—'),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _FeaturedSermonCard extends ConsumerWidget {
  const _FeaturedSermonCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final async = ref.watch(adminSermonsProvider);
    return PremiumCard(
      onTap: () => context.push(AdminRoutes.sermons),
      child: Row(
        children: [
          Icon(Icons.star_border, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: async.when(
              data: (sermons) {
                final Sermon? featured = sermons
                    .cast<Sermon?>()
                    .firstWhere((s) => s!.isFeatured, orElse: () => null);
                return Text(
                  featured == null
                      ? 'No sermon is currently featured'
                      : 'Featured: ${featured.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              },
              loading: () => const Text('…'),
              error: (error, stackTrace) => const Text('—'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _PinnedAnnouncementsCard extends ConsumerWidget {
  const _PinnedAnnouncementsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final async = ref.watch(adminAnnouncementsProvider);
    return PremiumCard(
      onTap: () => context.push(AdminRoutes.announcements),
      child: Row(
        children: [
          Icon(Icons.push_pin_outlined, color: scheme.primary),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Text('Pinned Announcements')),
          async.when(
            data: (announcements) {
              final count = announcements.where((a) => a.isPinned).length;
              return CountBadge(count: count);
            },
            loading: () => const Text('…'),
            error: (error, stackTrace) => const Text('—'),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        key: const Key('adminDrawerList'),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        children: [
          const DrawerHeader(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text('Awaken Admin'),
            ),
          ),
          _DrawerItem(
            icon: Icons.dashboard_outlined,
            label: 'Overview',
            onTap: () => Navigator.pop(context),
          ),
          const _DrawerSectionLabel('Content'),
          const _DrawerItem(
            icon: Icons.play_circle_outline,
            label: 'Sermons & Podcasts',
            route: AdminRoutes.sermons,
          ),
          const _DrawerItem(
            icon: Icons.event_outlined,
            label: 'Events',
            route: AdminRoutes.events,
          ),
          const _DrawerItem(
            icon: Icons.campaign_outlined,
            label: 'Announcements',
            route: AdminRoutes.announcements,
          ),
          const _DrawerItem(
            icon: Icons.auto_awesome_outlined,
            label: 'Prophetic Word & Daily Content',
            route: AdminRoutes.prophetic,
          ),
          const _DrawerItem(
            icon: Icons.live_tv_outlined,
            label: 'Live TV',
            route: AdminRoutes.liveStream,
          ),
          const _DrawerItem(
            icon: Icons.diversity_3_outlined,
            label: 'Ministries',
            route: AdminRoutes.ministries,
          ),
          const _DrawerItem(
            icon: Icons.menu_book_outlined,
            label: 'Bible Study',
            route: AdminRoutes.bibleStudy,
          ),
          const _DrawerItem(
            icon: Icons.video_call_outlined,
            label: 'Video Calls',
            route: AdminRoutes.videoCalls,
          ),
          const _DrawerSectionLabel('Giving'),
          const _DrawerItem(
            icon: Icons.payments_outlined,
            label: 'Giving Overview',
            route: AdminRoutes.giving,
          ),
          const _DrawerItem(
            icon: Icons.fact_check_outlined,
            label: 'Approvals',
            route: AdminRoutes.approvals,
          ),
          const _DrawerItem(
            icon: Icons.people_outline,
            label: 'Users',
            route: AdminRoutes.users,
          ),
          const _DrawerItem(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            route: AdminRoutes.notifications,
          ),
          const _DrawerItem(
            icon: Icons.bar_chart_outlined,
            label: 'Reports & Analytics',
            route: AdminRoutes.reports,
          ),
          const _DrawerItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            route: AdminRoutes.settings,
          ),
        ],
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  const _DrawerSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    this.route,
    this.onTap,
  }) : assert(
         route != null || onTap != null,
         'a drawer item needs a route to push or an explicit onTap',
       );

  final IconData icon;
  final String label;
  final String? route;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap:
          onTap ??
          () {
            Navigator.pop(context);
            unawaited(context.push(route!));
          },
    );
  }
}
