import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/admin_routes.dart';
import '../../../core/theming/app_spacing.dart';
import '../../../features/admin_console/domain/entities/admin_user.dart';
import '../../../features/admin_console/presentation/providers/admin_live_stream_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_overview_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_sermons_provider.dart';
import '../../../features/admin_console/presentation/providers/admin_users_provider.dart';
import '../../../features/admin_console/presentation/screens/admin_home_screen.dart';
import '../../../features/church_hub/domain/entities/service_time.dart';
import '../../../features/giving/domain/entities/admin_gift.dart';
import '../../../features/giving/domain/entities/gift.dart';
import '../../../features/giving/presentation/providers/all_gifts_provider.dart';
import '../../../features/giving/presentation/utils/currency_formatting.dart';
import '../../../features/live_church/domain/entities/sermon.dart';
import '../../../features/live_church/domain/entities/tv_channel.dart';
import '../../../features/live_church/presentation/providers/media_server_provider.dart';
import '../../../features/live_production/presentation/providers/studio_controller.dart';
import '../../../features/profile/domain/entities/profile.dart';
import '../../../features/profile/presentation/providers/current_profile_provider.dart';
import 'broadcast_status.dart';
import 'dashboard_widgets.dart';

/// The desktop dashboard: a broadcast status board first (is the church on
/// air, and where is the chain broken?), then one tab per role.
class DashboardDesktopScreen extends ConsumerWidget {
  const DashboardDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(currentProfileProvider);
    return asyncProfile.when(
      data: (profile) => profile.role == UserRole.admin ? const _DashboardBody() : const AdminAccessDeniedView(),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => const AdminAccessDeniedView(),
    );
  }
}

class _DashboardBody extends ConsumerStatefulWidget {
  const _DashboardBody();

  @override
  ConsumerState<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends ConsumerState<_DashboardBody> {
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    // Status is only worth showing while it's current.
    _refresh = Timer.periodic(const Duration(seconds: 30), (_) {
      ref
        ..invalidate(serverHealthProvider)
        ..invalidate(tvChannelSignalProvider)
        ..invalidate(liveSignalProvider);
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
            sliver: SliverToBoxAdapter(child: _BroadcastBoard()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
            sliver: SliverToBoxAdapter(child: _RoleTabs()),
          ),
        ],
        body: const TabBarView(
          children: [_OverviewTab(), _OfficeTab(), _LeadershipTab(), _MediaTab()],
        ),
      ),
    );
  }
}

class _RoleTabs extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: const TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerHeight: 0,
        tabs: [
          Tab(text: 'Overview'),
          Tab(text: 'Office'),
          Tab(text: 'Leadership'),
          Tab(text: 'Media'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Broadcast board: the chain, plus what's on and what's next.

class _BroadcastBoard extends ConsumerWidget {
  const _BroadcastBoard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StudioSession studio = ref.watch(studioControllerProvider);
    final AsyncValue<Signal> server = ref.watch(serverHealthProvider);
    final AsyncValue<Signal> tv = ref.watch(tvChannelSignalProvider);
    final AsyncValue<LiveSignal> live = ref.watch(liveSignalProvider);

    final bool engineUp = studio.engine == EngineStatus.connected;
    final int phones = engineUp ? (studio.mixer?.cameras.where((c) => c.connected).length ?? 0) : 0;
    final String studioLive = studio.mixer?.live.state ?? 'off';
    final bool onAir = live.value?.signal == Signal.up;

    final List<ChainNode> chain = [
      ChainNode(
        label: 'Phones',
        detail: engineUp ? '$phones connected' : 'Studio closed',
        signal: !engineUp ? Signal.off : (phones > 0 ? Signal.up : Signal.down),
      ),
      ChainNode(
        label: 'Studio',
        detail: switch ((engineUp, studioLive)) {
          (false, _) => 'Not running',
          (true, 'live') => 'Sending',
          (true, 'connecting' || 'reconnecting') => 'Connecting…',
          _ => 'Ready',
        },
        signal: switch ((engineUp, studioLive)) {
          (false, _) => Signal.off,
          (true, 'live') => Signal.up,
          (true, 'connecting' || 'reconnecting') => Signal.checking,
          _ => Signal.up,
        },
      ),
      ChainNode(
        label: 'Server',
        detail: switch (server.value) {
          Signal.up => 'Healthy',
          Signal.down => 'Not responding',
          null => 'Checking…',
          _ => 'Unknown',
        },
        signal: server.value ?? Signal.checking,
      ),
      ChainNode(
        label: 'Members app',
        detail: switch (live.value) {
          LiveSignal(signal: Signal.up) => 'Live service',
          LiveSignal(stale: true) => 'Marked live, no stream',
          _ when tv.value == Signal.up => '24/7 channel',
          null => 'Checking…',
          _ => 'Off air',
        },
        signal: switch (live.value) {
          LiveSignal(signal: Signal.up) => Signal.up,
          LiveSignal(stale: true) => Signal.down,
          _ when tv.value == Signal.up => Signal.up,
          null => Signal.checking,
          _ => Signal.off,
        },
      ),
      const ChainNode(label: 'Facebook', detail: 'Not connected', signal: Signal.off),
      const ChainNode(label: 'YouTube', detail: 'Not connected', signal: Signal.off),
    ];

    return BoardCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Broadcast', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              OnAirPill(onAir: onAir, since: live.value?.segment?.startedAt),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          BroadcastChain(nodes: chain),
          const SizedBox(height: AppSpacing.lg),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          const _NowNextRow(),
        ],
      ),
    );
  }
}

class _NowNextRow extends ConsumerWidget {
  const _NowNextRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<TvScheduleEntry>> schedule = ref.watch(tvScheduleProvider);
    final AsyncValue<List<ServiceTime>> services = ref.watch(adminServiceTimesProvider);
    final DateTime now = DateTime.now();

    final ({TvScheduleEntry entry, DateTime at})? onNow = schedule.whenOrNull(data: (s) => airingAt(s, now));
    final ({TvScheduleEntry entry, DateTime at})? upNext = schedule.whenOrNull(data: (s) => nextAiring(s, now));
    final ({ServiceTime service, DateTime at})? nextService = services.whenOrNull(
      data: (s) => nextServiceAfter(s, now),
    );

    return Wrap(
      spacing: AppSpacing.xxl,
      runSpacing: AppSpacing.sm,
      children: [
        InfoPair(
          icon: Icons.live_tv_outlined,
          label: '24/7 now',
          value: schedule.isLoading ? '…' : (onNow == null ? 'Filler loop' : mediaTitle(onNow.entry.title)),
        ),
        InfoPair(
          icon: Icons.schedule,
          label: 'Up next',
          value: schedule.isLoading
              ? '…'
              : upNext == null
              ? 'Nothing scheduled this week'
              : '${mediaTitle(upNext.entry.title)} · ${relativeDay(upNext.at, now)} ${hhmm(upNext.at)}',
        ),
        InfoPair(
          icon: Icons.church_outlined,
          label: 'Next service',
          value: services.isLoading
              ? '…'
              : nextService == null
              ? 'No service times set'
              : '${nextService.service.label} · ${relativeDay(nextService.at, now)} ${hhmm(nextService.at)}',
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Overview

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AdminGift>> gifts = ref.watch(allGiftsProvider);
    final DateTime now = DateTime.now();
    return TabScroll(
      children: [
        _KpiRow(now: now),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, c) {
            final Widget trend = BoardCard(
              title: 'Giving, last 12 weeks',
              child: gifts.when(
                data: (g) => WeeklyBars(height: 220, values: weeklyTotalsCents(g, now, 12), now: now, money: true),
                loading: () => const SizedBox(height: 220, child: Center(child: CircularProgressIndicator())),
                error: (error, stackTrace) => const EmptyNote("Couldn't load giving."),
              ),
            );
            const Widget attention = _NeedsAttention();
            if (c.maxWidth < 900) {
              return Column(
                children: [
                  trend,
                  const SizedBox(height: AppSpacing.lg),
                  attention,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: trend),
                const SizedBox(width: AppSpacing.lg),
                const Expanded(child: attention),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _KpiRow extends ConsumerWidget {
  const _KpiRow({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<int> total = ref.watch(totalUserCountProvider);
    final AsyncValue<int> fresh = ref.watch(newUserCountProvider);
    final AsyncValue<List<AdminGift>> gifts = ref.watch(allGiftsProvider);
    final AsyncValue<List<Sermon>> sermons = ref.watch(adminSermonsProvider);

    final int? thisMonth = gifts.whenOrNull(data: (g) => monthTotalCents(g, now.year, now.month));
    final DateTime lastMonthDate = DateTime(now.year, now.month - 1);
    final int? lastMonth = gifts.whenOrNull(data: (g) => monthTotalCents(g, lastMonthDate.year, lastMonthDate.month));

    return KpiStrip(
      items: [
        Kpi(
          label: 'Members',
          value: total.whenOrNull(data: (v) => '$v'),
          error: total.hasError,
        ),
        Kpi(
          label: 'New this week',
          value: fresh.whenOrNull(data: (v) => '$v'),
          error: fresh.hasError,
        ),
        Kpi(
          label: 'Giving this month',
          value: thisMonth == null ? null : formatAmountCents(thisMonth),
          error: gifts.hasError,
          comparison: (thisMonth == null || lastMonth == null)
              ? null
              : lastMonth == 0
              ? 'No giving last month'
              : '${thisMonth >= lastMonth ? '+' : '−'}${((thisMonth - lastMonth).abs() * 100 / lastMonth).round()}% vs last month',
        ),
        Kpi(
          label: 'Sermons this month',
          value: sermons.whenOrNull(
            data: (s) => '${s.where((x) => x.publishedAt.year == now.year && x.publishedAt.month == now.month).length}',
          ),
          error: sermons.hasError,
        ),
      ],
    );
  }
}

/// Real, actionable problems only. Empty means nothing needs anyone.
class _NeedsAttention extends ConsumerWidget {
  const _NeedsAttention();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MediaServerItem>> media = ref.watch(mediaServerItemsProvider);
    final AsyncValue<Signal> server = ref.watch(serverHealthProvider);
    final AsyncValue<LiveSignal> live = ref.watch(liveSignalProvider);
    final AsyncValue<List<TvScheduleEntry>> schedule = ref.watch(tvScheduleProvider);

    final List<AttentionItem> items = [
      if (server.value == Signal.down)
        const AttentionItem(
          severity: Severity.critical,
          text: "The media server isn't responding. Live, the 24/7 channel and uploads are affected.",
        ),
      if (live.value?.stale ?? false)
        const AttentionItem(
          severity: Severity.warning,
          text: 'A live service is still marked live but nothing is streaming. End it in Live TV.',
          action: ('Open Live TV', AdminRoutes.liveStream),
        ),
      ...?media.whenOrNull(
        data: (items) {
          final int failed = items.where((m) => m.status == 'failed').length;
          final int processing = items.where((m) => m.status == 'processing' || m.status == 'uploading').length;
          return [
            if (failed > 0)
              AttentionItem(
                severity: Severity.warning,
                text: '$failed upload${failed == 1 ? '' : 's'} failed to process.',
                action: ('Open Live TV', AdminRoutes.liveStream),
              ),
            if (processing > 0)
              AttentionItem(
                severity: Severity.info,
                text: '$processing upload${processing == 1 ? ' is' : 's are'} still processing.',
              ),
          ];
        },
      ),
      ...?schedule.whenOrNull(
        data: (s) {
          final DateTime now = DateTime.now();
          final bool anyToday = s.any(
            (e) => occurrencesBetween(e, now, DateTime(now.year, now.month, now.day + 1)).isNotEmpty,
          );
          return [
            if (!anyToday)
              const AttentionItem(
                severity: Severity.info,
                text: 'Nothing else is scheduled on the 24/7 channel today; it will play filler.',
                action: ('Schedule', AdminRoutes.liveStream),
              ),
          ];
        },
      ),
    ];

    return BoardCard(
      title: 'Needs attention',
      child: items.isEmpty
          ? const EmptyNote('All clear. Nothing needs action right now.', positive: true)
          : Column(children: [for (final item in items) AttentionRow(item: item)]),
    );
  }
}

// ---------------------------------------------------------------------------
// Office

class _OfficeTab extends ConsumerWidget {
  const _OfficeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AdminGift>> gifts = ref.watch(allGiftsProvider);
    final AsyncValue<List<AdminUser>> users = ref.watch(adminUsersProvider);
    final AsyncValue<List<Sermon>> sermons = ref.watch(adminSermonsProvider);

    final Widget recentGifts = BoardCard(
      title: 'Recent gifts',
      trailing: TextButton(onPressed: () => context.go(AdminRoutes.giving), child: const Text('All giving')),
      child: gifts.when(
        data: (g) {
          final List<AdminGift> recent = [...g]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (recent.isEmpty) return const EmptyNote('No gifts yet.');
          return Column(
            children: [
              for (final gift in recent.take(8))
                ListRow(
                  title: gift.memberName,
                  subtitle: '${gift.fundName ?? 'General'} · ${shortDate(gift.createdAt)}',
                  trailing: formatAmountCents(gift.amountCents),
                  muted: gift.status != GiftStatus.succeeded,
                  badge: gift.status == GiftStatus.succeeded ? null : gift.status.name,
                ),
            ],
          );
        },
        loading: () => const LoadingRows(),
        error: (error, stackTrace) => const EmptyNote("Couldn't load gifts."),
      ),
    );

    final Widget newMembers = BoardCard(
      title: 'Newest members',
      trailing: TextButton(onPressed: () => context.go(AdminRoutes.users), child: const Text('All members')),
      child: users.when(
        data: (u) {
          final List<AdminUser> recent = [...u]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (recent.isEmpty) return const EmptyNote('No members yet.');
          return Column(
            children: [
              for (final user in recent.take(8))
                ListRow(
                  title: user.displayName?.isNotEmpty ?? false ? user.displayName! : (user.email ?? 'Unnamed member'),
                  subtitle: 'Joined ${shortDate(user.createdAt)}',
                  badge: user.role == UserRole.admin ? 'Admin' : null,
                ),
            ],
          );
        },
        loading: () => const LoadingRows(),
        error: (error, stackTrace) => const EmptyNote("Couldn't load members."),
      ),
    );

    final Widget recentSermons = BoardCard(
      title: 'Latest sermons',
      trailing: TextButton(onPressed: () => context.go(AdminRoutes.sermons), child: const Text('Manage')),
      child: sermons.when(
        data: (s) {
          final List<Sermon> recent = [...s]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
          if (recent.isEmpty) return const EmptyNote('No sermons yet.');
          return Column(
            children: [
              for (final sermon in recent.take(6))
                ListRow(title: sermon.title, subtitle: shortDate(sermon.publishedAt)),
            ],
          );
        },
        loading: () => const LoadingRows(),
        error: (error, stackTrace) => const EmptyNote("Couldn't load sermons."),
      ),
    );

    return TabScroll(
      children: [
        ResponsiveColumns(children: [recentGifts, newMembers, recentSermons]),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Leadership

class _LeadershipTab extends ConsumerWidget {
  const _LeadershipTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AdminGift>> gifts = ref.watch(allGiftsProvider);
    final AsyncValue<List<AdminUser>> users = ref.watch(adminUsersProvider);
    final DateTime now = DateTime.now();

    return TabScroll(
      children: [
        _KpiRow(now: now),
        const SizedBox(height: AppSpacing.lg),
        ResponsiveColumns(
          minColumnWidth: 420,
          children: [
            BoardCard(
              title: 'Giving by month',
              child: gifts.when(
                data: (g) => MonthlyBars(height: 240, values: monthlyTotalsCents(g, now, 12), now: now),
                loading: () => const SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
                error: (error, stackTrace) => const EmptyNote("Couldn't load giving."),
              ),
            ),
            BoardCard(
              title: 'New members per week',
              child: users.when(
                data: (u) => WeeklyBars(
                  height: 240,
                  values: weeklyCounts(u.map((x) => x.createdAt), now, 12),
                  now: now,
                  money: false,
                ),
                loading: () => const SizedBox(height: 240, child: Center(child: CircularProgressIndicator())),
                error: (error, stackTrace) => const EmptyNote("Couldn't load members."),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Media

class _MediaTab extends ConsumerWidget {
  const _MediaTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<TvScheduleEntry>> schedule = ref.watch(tvScheduleProvider);
    final AsyncValue<List<MediaServerItem>> media = ref.watch(mediaServerItemsProvider);
    final DateTime now = DateTime.now();

    final Widget actions = BoardCard(
      title: 'Quick actions',
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          FilledButton.icon(
            onPressed: () => context.go(AdminRoutes.studio),
            icon: const Icon(Icons.videocam_outlined),
            label: const Text('Open Studio'),
            style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 44))),
          ),
          OutlinedButton.icon(
            onPressed: () => context.go(AdminRoutes.sermons),
            icon: const Icon(Icons.upload_outlined),
            label: const Text('Upload a sermon'),
            style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 44))),
          ),
          OutlinedButton.icon(
            onPressed: () => context.go(AdminRoutes.liveStream),
            icon: const Icon(Icons.event_note_outlined),
            label: const Text('Edit 24/7 schedule'),
            style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(0, 44))),
          ),
        ],
      ),
    );

    final Widget today = BoardCard(
      title: 'Airing in the next 24 hours',
      child: schedule.when(
        data: (s) {
          final List<({TvScheduleEntry entry, DateTime at})> upcoming = [
            for (final e in s)
              for (final at in occurrencesBetween(
                e,
                now.subtract(const Duration(hours: 2)),
                now.add(const Duration(hours: 24)),
              ))
                if (at.add(Duration(seconds: e.durationSeconds ?? 0)).isAfter(now)) (entry: e, at: at),
          ]..sort((a, b) => a.at.compareTo(b.at));
          if (upcoming.isEmpty) return const EmptyNote('Nothing scheduled; the channel plays filler.');
          return Column(
            children: [
              for (final u in upcoming)
                ListRow(
                  title: mediaTitle(u.entry.title),
                  subtitle:
                      '${relativeDay(u.at, now)} ${hhmm(u.at)}'
                      '${u.entry.durationSeconds == null ? '' : ' · ${(u.entry.durationSeconds! / 60).round()} min'}',
                  badge: !u.at.isAfter(now) ? 'On now' : null,
                  badgeTone: BadgeTone.live,
                ),
            ],
          );
        },
        loading: () => const LoadingRows(),
        error: (error, stackTrace) => const EmptyNote("Couldn't reach the media server."),
      ),
    );

    final Widget library = BoardCard(
      title: 'Media library',
      child: media.when(
        data: (items) {
          int count(bool Function(MediaServerItem) test) => items.where(test).length;
          return Column(
            children: [
              ListRow(title: 'Ready to air', trailing: '${count((m) => m.isReady)}'),
              ListRow(
                title: 'Processing',
                trailing: '${count((m) => m.status == 'processing' || m.status == 'uploading')}',
              ),
              ListRow(
                title: 'Failed',
                trailing: '${count((m) => m.status == 'failed')}',
                badge: count((m) => m.status == 'failed') > 0 ? 'Check' : null,
              ),
              ListRow(title: 'Filler clips', trailing: '${count((m) => m.isFiller)}'),
            ],
          );
        },
        loading: () => const LoadingRows(),
        error: (error, stackTrace) => const EmptyNote("Couldn't reach the media server."),
      ),
    );

    return TabScroll(
      children: [
        actions,
        const SizedBox(height: AppSpacing.lg),
        ResponsiveColumns(children: [today, library]),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Data helpers (pure; unit-testable).

int monthTotalCents(List<AdminGift> gifts, int year, int month) => gifts
    .where((g) => g.status == GiftStatus.succeeded && g.createdAt.year == year && g.createdAt.month == month)
    .fold(0, (sum, g) => sum + g.amountCents);

DateTime _weekStart(DateTime d) => DateTime(d.year, d.month, d.day).subtract(Duration(days: d.weekday - 1));

/// Totals per Monday-start week, oldest first, ending with this week.
List<double> weeklyTotalsCents(List<AdminGift> gifts, DateTime now, int weeks) {
  final DateTime first = _weekStart(now).subtract(Duration(days: 7 * (weeks - 1)));
  final List<double> out = List.filled(weeks, 0);
  for (final g in gifts) {
    if (g.status != GiftStatus.succeeded || g.createdAt.isBefore(first)) continue;
    final int i = _weekStart(g.createdAt).difference(first).inDays ~/ 7;
    if (i >= 0 && i < weeks) out[i] += g.amountCents / 100;
  }
  return out;
}

List<double> weeklyCounts(Iterable<DateTime> dates, DateTime now, int weeks) {
  final DateTime first = _weekStart(now).subtract(Duration(days: 7 * (weeks - 1)));
  final List<double> out = List.filled(weeks, 0);
  for (final d in dates) {
    if (d.isBefore(first)) continue;
    final int i = _weekStart(d).difference(first).inDays ~/ 7;
    if (i >= 0 && i < weeks) out[i] += 1;
  }
  return out;
}

List<double> monthlyTotalsCents(List<AdminGift> gifts, DateTime now, int months) => [
  for (int i = months - 1; i >= 0; i--)
    () {
      final DateTime m = DateTime(now.year, now.month - i);
      return monthTotalCents(gifts, m.year, m.month) / 100;
    }(),
];

(int, int) _hm(String t) {
  final List<String> p = t.split(':');
  return (int.tryParse(p[0]) ?? 0, p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
}

/// Start times of [e] within [from, to). Weekly entries repeat on dayOfWeek
/// (0 = Sunday); one-off entries air on airDate.
List<DateTime> occurrencesBetween(TvScheduleEntry e, DateTime from, DateTime to) {
  final (int h, int m) = _hm(e.startTime);
  final List<DateTime> out = [];
  if (e.airDate != null) {
    final DateTime? d = DateTime.tryParse(e.airDate!);
    if (d != null) {
      final DateTime at = DateTime(d.year, d.month, d.day, h, m);
      if (!at.isBefore(from) && at.isBefore(to)) out.add(at);
    }
    return out;
  }
  if (e.dayOfWeek == null) return out;
  for (
    DateTime day = DateTime(from.year, from.month, from.day);
    day.isBefore(to);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (day.weekday % 7 != e.dayOfWeek) continue;
    final DateTime at = DateTime(day.year, day.month, day.day, h, m);
    if (!at.isBefore(from) && at.isBefore(to)) out.add(at);
  }
  return out;
}

({TvScheduleEntry entry, DateTime at})? airingAt(List<TvScheduleEntry> s, DateTime now) {
  for (final e in s) {
    final int dur = e.durationSeconds ?? 0;
    if (dur <= 0) continue;
    for (final at in occurrencesBetween(e, now.subtract(Duration(seconds: dur)), now.add(const Duration(seconds: 1)))) {
      if (!at.isAfter(now) && at.add(Duration(seconds: dur)).isAfter(now)) return (entry: e, at: at);
    }
  }
  return null;
}

({TvScheduleEntry entry, DateTime at})? nextAiring(List<TvScheduleEntry> s, DateTime now) {
  ({TvScheduleEntry entry, DateTime at})? best;
  for (final e in s) {
    for (final at in occurrencesBetween(e, now.add(const Duration(seconds: 1)), now.add(const Duration(days: 8)))) {
      if (best == null || at.isBefore(best.at)) best = (entry: e, at: at);
    }
  }
  return best;
}

({ServiceTime service, DateTime at})? nextServiceAfter(List<ServiceTime> services, DateTime now) {
  ({ServiceTime service, DateTime at})? best;
  for (final s in services.where((s) => s.isActive)) {
    final (int h, int m) = _hm(s.startTime);
    for (int add = 0; add < 8; add++) {
      final DateTime day = DateTime(now.year, now.month, now.day + add);
      if (day.weekday % 7 != s.dayOfWeek) continue;
      final DateTime at = DateTime(day.year, day.month, day.day, h, m);
      if (at.isAfter(now) && (best == null || at.isBefore(best.at))) best = (service: s, at: at);
    }
  }
  return best;
}

String hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

const List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String relativeDay(DateTime d, DateTime now) {
  final int diff = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
  return switch (diff) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => _days[d.weekday - 1],
  };
}

String shortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}${d.year == DateTime.now().year ? '' : ' ${d.year}'}';

/// "28 Nov 2026": the one date format for records in tables (always with
/// the year, so a list never mixes "28 Nov" and "28 Nov 2025").
String fullDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// A programme title for display: uploads default their title to the file
/// name, so drop a trailing video/audio extension ("Service.mp4" -> "Service").
String mediaTitle(String title) =>
    title.replaceFirst(RegExp(r'\.(mp4|mov|m4v|mkv|webm|avi|mp3|m4a|wav|aac)$', caseSensitive: false), '');

String monthLabel(int month) => _months[(month - 1) % 12];

double niceCeil(double v) {
  if (v <= 0) return 1;
  final double mag = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  for (final double step in [1, 2, 2.5, 5, 10]) {
    if (step * mag >= v) return step * mag;
  }
  return 10 * mag;
}
