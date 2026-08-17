import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../domain/catalog_table_spec.dart';
import '../widgets/admin_catalog_form.dart';

/// Thin screen wrapper around [AdminCatalogForm] — the same
/// "screen owns navigation, the form widget owns field state and never
/// navigates itself" split `TestimonyFormScreen`/`DreamEntryFormScreen`
/// established.
class AdminCatalogFormScreen extends StatelessWidget {
  const AdminCatalogFormScreen({
    required this.spec,
    this.existingRow,
    super.key,
  });

  final CatalogTableSpec spec;
  final Map<String, dynamic>? existingRow;

  @override
  Widget build(BuildContext context) {
    final bool isEditing = existingRow != null;
    return Scaffold(
      appBar: PremiumAppBar(
        title: isEditing ? 'Edit ${spec.singularLabel}' : 'New ${spec.singularLabel}',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: AdminCatalogForm(
              spec: spec,
              existingRow: existingRow,
              onSaved: () => context.pop(),
            ),
          ),
        ),
      ),
    );
  }
}
