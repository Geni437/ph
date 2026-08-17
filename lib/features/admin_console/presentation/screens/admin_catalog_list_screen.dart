import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/admin_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../domain/catalog_table_spec.dart';
import '../providers/catalog_delete_view_model.dart';
import '../providers/catalog_rows_provider.dart';

/// One generic list screen, reused for every table in
/// `adminCatalogTables` — the row shown is driven entirely by [spec],
/// not hardcoded per table.
class AdminCatalogListScreen extends ConsumerWidget {
  const AdminCatalogListScreen({required this.spec, super.key});

  final CatalogTableSpec spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRows = ref.watch(catalogRowsProvider(spec));

    return Scaffold(
      appBar: PremiumAppBar(
        title: spec.pluralLabel,
        actions: [
          IconButton(
            tooltip: 'Add ${spec.singularLabel}',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(AdminRoutes.catalogNew(spec.tableKey)),
          ),
        ],
      ),
      body: asyncRows.when(
        data: (rows) {
          if (rows.isEmpty) {
            return _EmptyState(message: 'No ${spec.pluralLabel.toLowerCase()} yet.');
          }
          return MaxWidthCenter(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: rows.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final row = rows[index];
                return _CatalogRowTile(spec: spec, row: row);
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _EmptyState(
          message: "Couldn't load ${spec.pluralLabel.toLowerCase()}.",
          onRetry: () => ref.invalidate(catalogRowsProvider(spec)),
        ),
      ),
    );
  }
}

class _CatalogRowTile extends ConsumerWidget {
  const _CatalogRowTile({required this.spec, required this.row});

  final CatalogTableSpec spec;
  final Map<String, dynamic> row;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, String id) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete this ${spec.singularLabel.toLowerCase()}?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(catalogDeleteViewModelProvider(spec, id).notifier).delete();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String id = row['id'] as String;
    final String title = row[spec.titleColumn]?.toString() ?? 'Untitled';
    final bool isDeleting = ref.watch(
      catalogDeleteViewModelProvider(spec, id).select((state) => state.isLoading),
    );

    return PremiumCard(
      onTap: () => context.push(
        AdminRoutes.catalogEdit(spec.tableKey, id),
        extra: row,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: textTheme.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isDeleting)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            IconButton(
              tooltip: 'Delete',
              icon: Icon(Icons.delete_outline, color: scheme.error),
              onPressed: () => _confirmDelete(context, ref, id),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
