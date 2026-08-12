import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/testimony.dart';
import '../providers/delete_testimony_view_model.dart';
import '../providers/testimony_form_view_model.dart';

/// Backs both creating a new testimony and editing an existing one —
/// pass [existingTestimony] to prefill and reveal the Delete action.
/// Self-contained, the same "owns its own field state and submit
/// handling" pattern `DreamEntryForm` established. Editing an already-
/// approved testimony silently un-approves it server-side (see
/// `TestimonyFormViewModel.save`) — there is no separate "unpublish"
/// control, any edit does it.
class TestimonyForm extends ConsumerStatefulWidget {
  const TestimonyForm({
    required this.onSaved,
    this.existingTestimony,
    super.key,
  });

  final Testimony? existingTestimony;
  final VoidCallback onSaved;

  @override
  ConsumerState<TestimonyForm> createState() => _TestimonyFormState();
}

class _TestimonyFormState extends ConsumerState<TestimonyForm> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.existingTestimony?.title ?? '',
  );
  late final TextEditingController _descriptionController =
      TextEditingController(text: widget.existingTestimony?.description ?? '');
  late bool _isPublic = widget.existingTestimony?.isPublic ?? true;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String description = _descriptionController.text.trim();
    if (description.isEmpty) {
      setState(() => _errorText = 'Please share your testimony.');
      return;
    }
    setState(() => _errorText = null);

    final String title = _titleController.text.trim();
    final notifier = ref.read(testimonyFormViewModelProvider.notifier);
    await notifier.save(
      id: widget.existingTestimony?.id,
      title: title.isEmpty ? null : title,
      description: description,
      isPublic: _isPublic,
    );

    if (!mounted) return;
    final state = ref.read(testimonyFormViewModelProvider);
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
    final Testimony? testimony = widget.existingTestimony;
    if (testimony == null) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this testimony?'),
        content: const Text('This permanently removes this testimony.'),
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
          .read(deleteTestimonyViewModelProvider(testimony.id).notifier)
          .delete();
      if (!mounted) return;
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isSaving = ref.watch(
      testimonyFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting = widget.existingTestimony != null &&
        ref.watch(
          deleteTestimonyViewModelProvider(
            widget.existingTestimony!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: 'Title (optional)',
          controller: _titleController,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Your testimony',
          hint: 'Share what God has done...',
          controller: _descriptionController,
          maxLines: 6,
          errorText: _errorText,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Share publicly', style: textTheme.titleSmall),
          subtitle: const Text(
            'Visible to the whole church once an admin approves it. '
            'Turn off to keep this testimony private to you.',
          ),
          value: _isPublic,
          onChanged: isBusy ? null : (value) => setState(() => _isPublic = value),
        ),
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: widget.existingTestimony == null
              ? 'Save Testimony'
              : 'Save Changes',
          isLoading: isSaving,
          onPressed: isBusy ? null : _save,
        ),
        if (widget.existingTestimony != null) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Delete Testimony',
            variant: PremiumButtonVariant.tertiary,
            isLoading: isDeleting,
            onPressed: isBusy ? null : _confirmDelete,
          ),
        ],
      ],
    );
  }
}
