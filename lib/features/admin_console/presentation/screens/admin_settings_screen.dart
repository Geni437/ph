import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/catalog_table_spec.dart';
import '../providers/admin_church_settings_provider.dart';
import '../widgets/church_info_card.dart';

/// App settings — Church Info (a singleton row, edited inline rather
/// than through a separate route) plus the Taxonomy sub-page (the
/// generic catalog editor, demoted here from its own top-level Drawer
/// section since it's pure lookup-table config, not day-to-day content).
class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncSettings = ref.watch(adminChurchSettingsProvider);

    return Scaffold(
      appBar: const PremiumAppBar(title: 'Settings'),
      body: MaxWidthCenter(
        child: ListView(
          key: const Key('adminSettingsBody'),
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            asyncSettings.when(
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
                      onPressed: () =>
                          ref.invalidate(adminChurchSettingsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Taxonomy', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final spec in adminCatalogTables)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PremiumCard(
                  onTap: () => context.push(AdminRoutes.catalog(spec.tableKey)),
                  child: Row(
                    children: [
                      const Icon(Icons.list_alt_outlined),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          spec.pluralLabel,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
