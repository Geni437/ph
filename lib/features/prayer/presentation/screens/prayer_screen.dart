import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/error/result.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../../core/widgets/premium_segmented_control.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../live_church/presentation/providers/live_service_providers.dart';
import '../../data/repositories/prayer_repository_impl.dart';
import '../../domain/entities/prayer_request.dart';
import '../../domain/entities/prayer_wall_post.dart';
import '../providers/prayer_providers.dart';
import '../widgets/ask_for_prayer_sheet.dart';
import '../widgets/my_prayer_request_card.dart';
import '../widgets/prayer_wall_card.dart';

enum PrayerTab { wall, mine }

/// Space under the last card so the Ask for prayer button never covers it.
const double _clearOfButton = 88;

/// Prayer: the community wall and the member's own requests, with "Ask for
/// prayer" always at hand.
class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({this.initialTab = PrayerTab.wall, super.key});

  final PrayerTab initialTab;

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends ConsumerState<PrayerScreen> {
  late PrayerTab _tab = widget.initialTab;

  bool get _signedIn => ref.read(signedInUserIdProvider) != null;

  Future<void> _ask() async {
    if (!_signedIn) {
      unawaited(context.push(AppRoutes.login));
      return;
    }
    final bool sent = await showAskForPrayerSheet(context);
    if (!sent || !mounted) return;
    ref
      ..invalidate(myPrayerRequestsProvider)
      ..invalidate(prayerWallProvider);
    setState(() => _tab = PrayerTab.mine);
  }

  Future<void> _pray(PrayerWallPost post) async {
    if (!_signedIn) {
      unawaited(context.push(AppRoutes.login));
      return;
    }
    final Failure? failure = await ref.read(prayerWallProvider.notifier).togglePrayed(post);
    if (failure != null && mounted) showPremiumToast(context, failureMessage(failure));
  }

  Future<void> _withdraw(PrayerRequest request) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Withdraw this request?',
      message: 'It will be removed for you and the pastors.',
      confirmLabel: 'Withdraw',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    final result = await ref.read(prayerRepositoryProvider).withdraw(request.id);
    if (!mounted) return;
    final Failure? failure = result.failureOrNull;
    if (failure != null) showPremiumToast(context, failureMessage(failure));
    ref
      ..invalidate(myPrayerRequestsProvider)
      ..invalidate(prayerWallProvider);
  }

  @override
  Widget build(BuildContext context) {
    final bool signedIn = ref.watch(signedInUserIdProvider) != null;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return PremiumScaffold(
      title: 'Prayer',
      // A compact pill low on the right, over the list (which leaves room
      // for it at the end), instead of a full-width bar.
      floatingActionButton: Theme(
        data: Theme.of(context).copyWith(
          floatingActionButtonTheme: Theme.of(context).floatingActionButtonTheme.copyWith(
            extendedSizeConstraints: const BoxConstraints.tightFor(height: 44),
            extendedPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            extendedIconLabelSpacing: AppSpacing.sm,
          ),
        ),
        child: FloatingActionButton.extended(
          onPressed: _ask,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 2,
          icon: const Icon(Icons.add, size: 20),
          label: Text(
            'Ask for prayer',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onPrimary, fontSize: 14),
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
            child: PremiumSegmentedControl<PrayerTab>(
              segments: const [
                PremiumSegment(value: PrayerTab.wall, label: 'Prayer wall'),
                PremiumSegment(value: PrayerTab.mine, label: 'My requests'),
              ],
              selected: _tab,
              onChanged: (tab) => setState(() => _tab = tab),
            ),
          ),
          Expanded(
            child: !signedIn
                ? _SignedOut(
                    message: _tab == PrayerTab.wall
                        ? 'Sign in to see the prayer wall and pray for others.'
                        : 'Sign in to ask for prayer and follow your requests.',
                  )
                : _tab == PrayerTab.wall
                ? _Wall(onPray: _pray)
                : _Mine(onWithdraw: _withdraw),
          ),
        ],
      ),
    );
  }
}

class _Wall extends ConsumerWidget {
  const _Wall({required this.onPray});

  final ValueChanged<PrayerWallPost> onPray;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<PrayerWallPost>> wall = ref.watch(prayerWallProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(prayerWallProvider.future),
      child: wall.when(
        loading: () => const _Loading(),
        error: (e, _) => _Message(
          text: e is Failure ? failureMessage(e) : "Couldn't load the prayer wall.",
          action: 'Try again',
          onAction: () => ref.invalidate(prayerWallProvider),
        ),
        data: (posts) => posts.isEmpty
            ? const _Message(text: 'No one has shared a request yet. Be the first to ask for prayer.')
            : NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (n.metrics.extentAfter < 400) unawaited(ref.read(prayerWallProvider.notifier).loadMore());
                  return false;
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, _clearOfButton),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => PrayerWallCard(post: posts[i], onPrayed: () => onPray(posts[i])),
                ),
              ),
      ),
    );
  }
}

class _Mine extends ConsumerWidget {
  const _Mine({required this.onWithdraw});

  final ValueChanged<PrayerRequest> onWithdraw;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<PrayerRequest>> mine = ref.watch(myPrayerRequestsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(myPrayerRequestsProvider.future),
      child: mine.when(
        loading: () => const _Loading(),
        error: (e, _) => _Message(
          text: e is Failure ? failureMessage(e) : "Couldn't load your requests.",
          action: 'Try again',
          onAction: () => ref.invalidate(myPrayerRequestsProvider),
        ),
        data: (requests) => requests.isEmpty
            ? const _Message(text: "You haven't asked for prayer yet.")
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, _clearOfButton),
                itemCount: requests.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (_, i) =>
                    MyPrayerRequestCard(request: requests[i], onWithdraw: () => onWithdraw(requests[i])),
              ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      SizedBox(height: 120),
      Center(child: CircularProgressIndicator()),
    ],
  );
}

/// A calm centred message (empty, error or signed out), still pull-to-refresh.
class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl, vertical: AppSpacing.giant),
      children: [
        Icon(Icons.volunteer_activism_outlined, size: 40, color: scheme.primary),
        const SizedBox(height: AppSpacing.md),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        if (action != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: TextButton(onPressed: onAction, child: Text(action!)),
          ),
        ],
      ],
    );
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) =>
      _Message(text: message, action: 'Sign in', onAction: () => context.push(AppRoutes.login));
}
