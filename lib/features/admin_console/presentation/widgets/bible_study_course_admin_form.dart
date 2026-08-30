import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../bible_study/domain/entities/bible_study_course.dart';
import '../providers/bible_study_course_delete_view_model.dart';
import '../providers/bible_study_course_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class BibleStudyCourseAdminForm extends ConsumerStatefulWidget {
  const BibleStudyCourseAdminForm({
    required this.onSaved,
    this.existingCourse,
    this.onCreated,
    super.key,
  });

  final BibleStudyCourse? existingCourse;
  final VoidCallback onSaved;

  /// Called instead of [onSaved] right after a brand-new course is
  /// created, with the created course — lets the screen jump straight
  /// into adding its days rather than popping back to the course list.
  final ValueChanged<BibleStudyCourse>? onCreated;

  @override
  ConsumerState<BibleStudyCourseAdminForm> createState() =>
      _BibleStudyCourseAdminFormState();
}

class _BibleStudyCourseAdminFormState
    extends ConsumerState<BibleStudyCourseAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingCourse?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingCourse?.description ?? '',
  );
  late final TextEditingController _sortOrder = TextEditingController(
    text: (widget.existingCourse?.sortOrder ?? 0).toString(),
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.existingCourse?.imageUrl ?? '',
  );
  late bool _isPublished = widget.existingCourse?.isPublished ?? false;
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _sortOrder.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    setState(() => _errorText = null);

    final bool isEditing = widget.existingCourse != null;
    final data = <String, dynamic>{
      'title': title,
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'image_url': _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
      // A brand-new course always starts as a draft — there's nothing
      // to show members yet. Publishing happens explicitly, once the
      // admin has added its days.
      'is_published': isEditing && _isPublished,
    };

    final notifier = ref.read(bibleStudyCourseFormViewModelProvider.notifier);
    final createdCourse = await notifier.save(
      id: widget.existingCourse?.id,
      data: data,
    );

    if (!mounted) return;
    final state = ref.read(bibleStudyCourseFormViewModelProvider);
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
    if (createdCourse != null && widget.onCreated != null) {
      widget.onCreated!(createdCourse);
      return;
    }
    widget.onSaved();
  }

  Future<void> _confirmDelete() async {
    final String? id = widget.existingCourse?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this course?',
      message:
          'This also deletes every lesson in this course. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref
        .read(bibleStudyCourseDeleteViewModelProvider(id).notifier)
        .delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingCourse != null;
    final bool isSaving = ref.watch(
      bibleStudyCourseFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          bibleStudyCourseDeleteViewModelProvider(
            widget.existingCourse!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 4,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumImagePickerField(
          label: 'Cover Image (optional)',
          controller: _imageUrl,
          storageFolder: 'bible-study',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Sort Order',
          controller: _sortOrder,
          keyboardType: TextInputType.number,
        ),
        if (isEditing) ...[
          const SizedBox(height: AppSpacing.lg),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Published'),
            subtitle: const Text('Visible to members once turned on.'),
            value: _isPublished,
            onChanged: (value) => setState(() => _isPublished = value),
          ),
        ],
        if (_errorText != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            _errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        PremiumButton(
          label: isEditing ? 'Save Changes' : 'Create Course',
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
