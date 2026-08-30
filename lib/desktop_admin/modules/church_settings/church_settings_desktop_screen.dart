import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theming/app_spacing.dart';
import '../../../core/widgets/premium_card.dart';
import '../../../features/admin_console/presentation/providers/admin_church_settings_provider.dart';
import '../../../features/admin_console/presentation/widgets/church_info_card.dart';

/// Just Church Info now — Taxonomy has its own top-level sidebar entry
/// on desktop (see `TaxonomyDesktopScreen`) instead of being buried at
/// the bottom of this screen the way mobile's `AdminSettingsScreen` does.
class ChurchSettingsDesktopScreen extends ConsumerWidget {
  const ChurchSettingsDesktopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSettings = ref.watch(adminChurchSettingsProvider);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 560,
          child: asyncSettings.when(
            data: (settings) => ChurchInfoCard(settings: settings),
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Church Info',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text("Couldn't load church info."),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => ref.invalidate(adminChurchSettingsProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
