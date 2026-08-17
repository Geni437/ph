import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/theming/theme_mode_provider.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../domain/entities/profile.dart';
import '../providers/current_profile_provider.dart';

/// The Profile tab — a genuine account screen the app didn't have
/// before this redesign. Hosts the identity summary and the two
/// controls (theme toggle, sign out) that used to live in Home's app
/// bar, where they crowded out the greeting they sat above.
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String? avatarUrl = profile.avatarUrl;

    return Column(
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: scheme.secondaryContainer,
          backgroundImage: avatarUrl == null
              ? null
              : CachedNetworkImageProvider(avatarUrl),
          child: avatarUrl == null
              ? Text(
                  profile.displayName.isEmpty
                      ? '?'
                      : profile.displayName[0].toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                )
              : null,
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
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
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
            child: Text(
              'Dark Mode',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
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
