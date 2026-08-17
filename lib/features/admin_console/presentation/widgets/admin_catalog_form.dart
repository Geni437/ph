import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/catalog_table_spec.dart';
import '../providers/catalog_delete_view_model.dart';
import '../providers/catalog_form_view_model.dart';
import '../providers/catalog_rows_provider.dart';

/// One generic create/edit form, reused for every table in
/// `adminCatalogTables` — the fields shown, their types, and the
/// assembled save payload are all driven by [spec].fields rather than
/// hardcoded per table. Pass [existingRow] to prefill and reveal Delete,
/// the same "existing entity present means editing" pattern
/// `TestimonyForm`/`DreamEntryForm` established — including owning its
/// own field state and calling [onSaved] rather than navigating itself,
/// so it's testable without a real router in the tree.
class AdminCatalogForm extends ConsumerStatefulWidget {
  const AdminCatalogForm({
    required this.spec,
    required this.onSaved,
    this.existingRow,
    super.key,
  });

  final CatalogTableSpec spec;
  final Map<String, dynamic>? existingRow;
  final VoidCallback onSaved;

  @override
  ConsumerState<AdminCatalogForm> createState() => _AdminCatalogFormState();
}

class _AdminCatalogFormState extends ConsumerState<AdminCatalogForm> {
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, bool> _boolValues = {};
  final Map<String, String?> _foreignKeyValues = {};
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final row = widget.existingRow;
    for (final field in widget.spec.fields) {
      switch (field.type) {
        case CatalogFieldType.text:
        case CatalogFieldType.optionalText:
        case CatalogFieldType.longText:
          _textControllers[field.column] = TextEditingController(
            text: row?[field.column]?.toString() ?? '',
          );
        case CatalogFieldType.sortOrder:
          _textControllers[field.column] = TextEditingController(
            text: (row?[field.column] as int?)?.toString() ?? '0',
          );
        case CatalogFieldType.boolean:
          _boolValues[field.column] = row?[field.column] as bool? ?? true;
        case CatalogFieldType.foreignKey:
          _foreignKeyValues[field.column] = row?[field.column] as String?;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _textControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final Map<String, dynamic> data = {};
    String? errorText;

    for (final field in widget.spec.fields) {
      switch (field.type) {
        case CatalogFieldType.text:
        case CatalogFieldType.longText:
          final String value = _textControllers[field.column]!.text.trim();
          if (value.isEmpty) errorText = '${field.label} is required.';
          data[field.column] = value;
        case CatalogFieldType.optionalText:
          final String value = _textControllers[field.column]!.text.trim();
          data[field.column] = value.isEmpty ? null : value;
        case CatalogFieldType.sortOrder:
          data[field.column] =
              int.tryParse(_textControllers[field.column]!.text.trim()) ?? 0;
        case CatalogFieldType.boolean:
          data[field.column] = _boolValues[field.column] ?? true;
        case CatalogFieldType.foreignKey:
          final String? value = _foreignKeyValues[field.column];
          if (value == null) errorText = '${field.label} is required.';
          data[field.column] = value;
      }
    }

    if (errorText != null) {
      setState(() => _errorText = errorText);
      return;
    }
    setState(() => _errorText = null);

    final notifier = ref.read(
      catalogFormViewModelProvider(widget.spec).notifier,
    );
    await notifier.save(
      id: widget.existingRow?['id'] as String?,
      data: data,
    );

    if (!mounted) return;
    final state = ref.read(catalogFormViewModelProvider(widget.spec));
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureText)),
      );
      return;
    }

    widget.onSaved();
  }

  Future<void> _confirmDelete() async {
    final String? id = widget.existingRow?['id'] as String?;
    if (id == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete this ${widget.spec.singularLabel.toLowerCase()}?'),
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
      await ref
          .read(catalogDeleteViewModelProvider(widget.spec, id).notifier)
          .delete();
      if (!mounted) return;
      widget.onSaved();
    }
  }

  Widget _buildField(CatalogFieldSpec field) {
    switch (field.type) {
      case CatalogFieldType.text:
      case CatalogFieldType.optionalText:
        return PremiumTextField(
          label: field.label,
          controller: _textControllers[field.column],
        );
      case CatalogFieldType.longText:
        return PremiumTextField(
          label: field.label,
          controller: _textControllers[field.column],
          maxLines: 5,
        );
      case CatalogFieldType.sortOrder:
        return PremiumTextField(
          label: field.label,
          controller: _textControllers[field.column],
          keyboardType: TextInputType.number,
        );
      case CatalogFieldType.boolean:
        return SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(field.label),
          value: _boolValues[field.column] ?? true,
          onChanged: (value) => setState(() => _boolValues[field.column] = value),
        );
      case CatalogFieldType.foreignKey:
        final CatalogTableSpec refSpec = field.referencedSpec!;
        final asyncOptions = ref.watch(catalogRowsProvider(refSpec));
        return asyncOptions.when(
          data: (rows) {
            if (rows.isEmpty) {
              return Text(
                'No ${refSpec.pluralLabel.toLowerCase()} yet — create a '
                '${refSpec.singularLabel.toLowerCase()} first.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              );
            }
            return DropdownButtonFormField<String>(
              initialValue: _foreignKeyValues[field.column],
              decoration: InputDecoration(labelText: field.label),
              items: rows
                  .map(
                    (row) => DropdownMenuItem(
                      value: row['id'] as String,
                      child: Text(row[field.foreignKeyLabelColumn]?.toString() ?? ''),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _foreignKeyValues[field.column] = value),
            );
          },
          loading: () => const LinearProgressIndicator(),
          error: (error, stackTrace) =>
              Text('Could not load ${field.label.toLowerCase()} options.'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingRow != null;
    final bool isSaving = ref.watch(
      catalogFormViewModelProvider(widget.spec).select((state) => state.isLoading),
    );
    final bool isDeleting = isEditing &&
        ref.watch(
          catalogDeleteViewModelProvider(
            widget.spec,
            widget.existingRow!['id'] as String,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final field in widget.spec.fields) ...[
          _buildField(field),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (_errorText != null) ...[
          Text(
            _errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        PremiumButton(
          label: isEditing ? 'Save Changes' : 'Save',
          isLoading: isSaving,
          onPressed: isBusy ? null : _save,
        ),
        if (isEditing) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Delete',
            variant: PremiumButtonVariant.tertiary,
            isLoading: isDeleting,
            onPressed: isBusy ? null : _confirmDelete,
          ),
        ],
      ],
    );
  }
}
