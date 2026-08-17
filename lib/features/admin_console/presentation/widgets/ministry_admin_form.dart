import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../ministries/domain/entities/ministry.dart';
import '../providers/admin_ministries_provider.dart';
import '../providers/ministry_delete_view_model.dart';
import '../providers/ministry_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
/// [Ministry.leaderId] is a plain paste-the-user-id field for now — a
/// proper member picker needs the admin Users directory, built later in
/// this same effort; see `docs/phase_admin_v2/KNOWN_ISSUES.md`.
class MinistryAdminForm extends ConsumerStatefulWidget {
  const MinistryAdminForm({
    required this.onSaved,
    this.existingMinistry,
    super.key,
  });

  final Ministry? existingMinistry;
  final VoidCallback onSaved;

  @override
  ConsumerState<MinistryAdminForm> createState() => _MinistryAdminFormState();
}

class _MinistryAdminFormState extends ConsumerState<MinistryAdminForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existingMinistry?.name ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingMinistry?.description ?? '',
  );
  late final TextEditingController _meetingSchedule = TextEditingController(
    text: widget.existingMinistry?.meetingSchedule ?? '',
  );
  late final TextEditingController _location = TextEditingController(
    text: widget.existingMinistry?.location ?? '',
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.existingMinistry?.imageUrl ?? '',
  );
  late final TextEditingController _leaderId = TextEditingController(
    text: widget.existingMinistry?.leaderId ?? '',
  );

  late String? _categoryId = widget.existingMinistry?.categoryId;
  String? _errorText;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _meetingSchedule.dispose();
    _location.dispose();
    _imageUrl.dispose();
    _leaderId.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Name is required.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'name': name,
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'meeting_schedule': _meetingSchedule.text.trim().isEmpty
          ? null
          : _meetingSchedule.text.trim(),
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'image_url': _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
      'category_id': _categoryId,
      'leader_id': _leaderId.text.trim().isEmpty ? null : _leaderId.text.trim(),
    };

    final notifier = ref.read(ministryFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingMinistry?.id, data: data);

    if (!mounted) return;
    final state = ref.read(ministryFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failureText)));
      return;
    }
    widget.onSaved();
  }

  Future<void> _confirmDelete() async {
    final String? id = widget.existingMinistry?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this ministry?',
      message:
          'This removes it from the app, including its membership requests. '
          'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(ministryDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingMinistry != null;
    final bool isSaving = ref.watch(
      ministryFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          ministryDeleteViewModelProvider(
            widget.existingMinistry!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;
    final asyncCategories = ref.watch(adminMinistryCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Name', controller: _name),
        const SizedBox(height: AppSpacing.lg),
        asyncCategories.when(
          data: (categories) => DropdownButtonFormField<String?>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category (optional)'),
            items: [
              const DropdownMenuItem(child: Text('None')),
              ...categories.map(
                (category) => DropdownMenuItem<String?>(
                  value: category.id,
                  child: Text(category.name),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (error, stackTrace) =>
              const Text('Could not load categories.'),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Meeting schedule (optional)',
          controller: _meetingSchedule,
          hint: 'e.g. Thursdays at 7pm',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Location (optional)', controller: _location),
        const SizedBox(height: AppSpacing.lg),
        PremiumImagePickerField(
          label: 'Image (optional)',
          controller: _imageUrl,
          storageFolder: 'ministries',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 4,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Leader user ID (optional)',
          controller: _leaderId,
          hint: "Paste a member's user ID",
        ),
        if (_errorText != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            _errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        PremiumButton(
          label: isEditing ? 'Save Changes' : 'Publish',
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
