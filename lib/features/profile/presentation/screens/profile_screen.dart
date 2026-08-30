import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/theme_mode_provider.dart';
import '../../../../core/widgets/avatar_picker.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../dream_journal/presentation/providers/my_dream_entries_provider.dart';
import '../../../events/presentation/providers/my_upcoming_events_provider.dart';
import '../../../prayer_requests/presentation/providers/my_prayer_requests_provider.dart';
import '../../../testimony_tracker/presentation/providers/my_testimonies_provider.dart';
import '../../domain/entities/profile.dart';
import '../providers/avatar_update_view_model.dart';
import '../providers/current_profile_provider.dart';

/// The Profile tab — a genuine account screen the app didn't have
/// before this redesign. Hosts the identity summary, a stat grid over
/// the signed-in user's own activity, a directory of "My X" screens,
/// and the two controls (theme toggle, sign out) that used to live in
/// Home's app bar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(currentProfileProvider);

    return PremiumScaffold(
      title: 'Profile',
      large: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: MaxWidthCenter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              asyncProfile.when(
                data: (profile) => _ProfileHeader(profile: profile),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stackTrace) => Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xxl,
                  ),
                  child: Center(
                    child: Text(
                      "Couldn't load your profile.",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _ProfileStatsGrid(),
              const SizedBox(height: AppSpacing.lg),
              const _ProfileRowList(),
              const SizedBox(height: AppSpacing.lg),
              const _ThemeToggleCard(),
              const SizedBox(height: AppSpacing.xl),
              PremiumButton(
                label: 'Sign Out',
                variant: PremiumButtonVariant.secondary,
                onPressed: () => _confirmSignOut(context, ref),
              ),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Text(
                  '${AppConfig.appName} · v${AppConfig.appVersion}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.profile});

  final Profile profile;

  Future<void> _onAvatarPicked(BuildContext context, WidgetRef ref, XFile file) async {
    await ref
        .read(avatarUpdateViewModelProvider.notifier)
        .updateAvatar(userId: profile.id, file: file);
    if (!context.mounted) return;
    final state = ref.read(avatarUpdateViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String message = error is Failure
          ? failureMessage(error)
          : "Couldn't update your photo. Please try again.";
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isUploading = ref.watch(
      avatarUpdateViewModelProvider.select((state) => state.isLoading),
    );

    return Column(
      children: [
        AvatarPicker(
          currentUrl: profile.avatarUrl,
          fallbackInitial: profile.displayName.isEmpty
              ? null
              : profile.displayName[0],
          isBusy: isUploading,
          radius: 44,
          onPicked: (file) => _onAvatarPicked(context, ref, file),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.displayName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: AppRadii.pillRadius,
          ),
          child: Text(
            profile.role == UserRole.admin ? 'Admin' : 'Member',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
          ),
        ),
      ],
    );
  }
}

/// A 4-stat summary over the signed-in user's own activity — reuses each
/// "My X" screen's existing provider rather than a dedicated count
/// endpoint, since each list is already small enough to fetch in full.
class _ProfileStatsGrid extends ConsumerWidget {
  const _ProfileStatsGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? prayers = ref.watch(myPrayerRequestsProvider).value?.length;
    final int? testimonies = ref.watch(myTestimoniesProvider).value?.length;
    final int? dreams = ref.watch(myDreamEntriesProvider).value?.length;
    final int? events = ref.watch(myUpcomingEventsProvider).value?.length;

    final List<(String, int?)> stats = [
      ('Prayers', prayers),
      ('Testimonies', testimonies),
      ('Dreams', dreams),
      ('Events', events),
    ];

    return Row(
      children: [
        for (int i = 0; i < stats.length; i++) ...[
          if (i != 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _StatTile(label: stats[i].$1, value: stats[i].$2),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.mdRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value?.toString() ?? '–', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// The directory of "My X" screens and other sections that don't have
/// their own bottom-nav tab (Ministries and Growth Tracker aren't part
/// of the 2026-08-17 redesign's screen set, but stay reachable here
/// rather than being dropped from the app).
class _ProfileRowList extends StatelessWidget {
  const _ProfileRowList();

  static const List<(IconData, String, String)> _rows = [
    (
      Icons.volunteer_activism_outlined,
      'My Prayer Requests',
      AppRoutes.myPrayerRequests,
    ),
    (Icons.auto_stories_outlined, 'My Testimonies', AppRoutes.myTestimonies),
    (Icons.nightlight_outlined, 'Dream Journal', AppRoutes.dreamJournal),
    (Icons.event_available_outlined, 'My Events', AppRoutes.myEvents),
    (Icons.bookmark_outline, 'Saved Sermons', AppRoutes.mySermons),
    (Icons.groups_outlined, 'Ministries', AppRoutes.ministries),
    (
      Icons.self_improvement_outlined,
      'Growth Tracker',
      AppRoutes.growthTracker,
    ),
    (Icons.receipt_long_outlined, 'Giving History', AppRoutes.givingHistory),
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.lgRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < _rows.length; i++)
            _ProfileRow(
              icon: _rows[i].$1,
              label: _rows[i].$2,
              route: _rows[i].$3,
              showDivider: i != _rows.length - 1,
            ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.route,
    required this.showDivider,
  });

  final IconData icon;
  final String label;
  final String route;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: scheme.outlineVariant))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: scheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
            Icon(Icons.chevron_right, size: 20, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggleCard extends ConsumerWidget {
  const _ThemeToggleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode = ref.watch(appThemeModeProvider);
    final bool isDark = themeMode == ThemeMode.dark;

    return PremiumCard(
      child: Row(
        children: [
          Icon(
            isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text('Dark Mode', style: Theme.of(context).textTheme.bodyLarge),
          ),
          Switch(
            value: isDark,
            onChanged: (_) =>
                ref.read(appThemeModeProvider.notifier).toggleLightDark(),
          ),
        ],
      ),
    );
  }
}
