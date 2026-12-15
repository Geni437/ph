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
import '../../../../core/widgets/premium_toggle.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/domain/entities/auth_status.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/profile.dart';
import '../providers/avatar_update_view_model.dart';
import '../providers/current_profile_provider.dart';

/// Account access — reached from the header icon on Home, not its own
/// tab, per design-handoff/DESIGN_SPEC.md (no Profile tab in the 5-tab
/// spec). Hosts the identity summary, a small "My X" directory, and the
/// theme toggle + sign out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AuthStatus authStatus =
        ref.watch(authStateChangesProvider).value ?? const AuthStatus.unknown();

    if (authStatus is! AuthStatusAuthenticated) {
      return const _SignedOutProfileScreen();
    }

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

/// Shown instead of the full Profile screen whenever no one is signed
/// in — reachable now that the login wall is gone, so this is the first
/// time a guest can land here, not an edge case.
class _SignedOutProfileScreen extends StatelessWidget {
  const _SignedOutProfileScreen();

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'Profile',
      large: true,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Sign in to your account',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Save sermons, track your giving, and pick up your Bible '
                  'Study plans where you left off.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: PremiumButton(label: 'Sign in', onPressed: () => context.push(AppRoutes.login)),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: PremiumButton(
                    label: 'Create an account',
                    variant: PremiumButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.register),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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

/// The small directory of "My X" screens that don't have their own
/// bottom-nav tab.
class _ProfileRowList extends StatelessWidget {
  const _ProfileRowList();

  static const List<(IconData, String, String)> _rows = [
    (Icons.bookmark_outline, 'Saved Sermons', AppRoutes.mySermons),
    (Icons.receipt_long_outlined, 'Giving History', AppRoutes.givingHistory),
    (Icons.volunteer_activism_outlined, 'My prayer requests', AppRoutes.myPrayerRequests),
    (Icons.event_outlined, 'My events', AppRoutes.myEvents),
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
          PremiumToggle(
            value: isDark,
            onChanged: (_) =>
                ref.read(appThemeModeProvider.notifier).toggleLightDark(),
          ),
        ],
      ),
    );
  }
}
