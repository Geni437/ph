import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../bible_study/domain/entities/bible_study_lesson.dart';
import '../providers/bible_study_lesson_delete_view_model.dart';
import '../providers/bible_study_lesson_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
/// [courseId] is fixed by the screen that opened this form (a lesson
/// always belongs to exactly the course the admin drilled into), not an
/// editable field here. [dayNumber] is display-only (the screen derives
/// it from position among the course's days) — there's no reordering UI,
/// so a day keeps the `sortOrder` it was created with; a new day always
/// gets appended, matching how the member-facing day picker numbers
/// days by position, not by a number the admin has to manage by hand.
class BibleStudyLessonAdminForm extends ConsumerStatefulWidget {
  const BibleStudyLessonAdminForm({
    required this.courseId,
    required this.onSaved,
    required this.dayNumber,
    required this.sortOrder,
    this.existingLesson,
    super.key,
  });

  final String courseId;
  final BibleStudyLesson? existingLesson;
  final VoidCallback onSaved;
  final int dayNumber;
  final int sortOrder;

  @override
  ConsumerState<BibleStudyLessonAdminForm> createState() =>
      _BibleStudyLessonAdminFormState();
}

class _BibleStudyLessonAdminFormState
    extends ConsumerState<BibleStudyLessonAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingLesson?.title ?? '',
  );
  late final TextEditingController _scriptureReference = TextEditingController(
    text: widget.existingLesson?.scriptureReference ?? '',
  );
  late final TextEditingController _body = TextEditingController(
    text: widget.existingLesson?.body ?? '',
  );
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _scriptureReference.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String body = _body.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (body.isEmpty) {
      setState(() => _errorText = 'Body is required.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'course_id': widget.courseId,
      'title': title,
      'scripture_reference': _scriptureReference.text.trim().isEmpty
          ? null
          : _scriptureReference.text.trim(),
      'body': body,
      'sort_order': widget.sortOrder,
    };

    final notifier = ref.read(bibleStudyLessonFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingLesson?.id, data: data);

    if (!mounted) return;
    final state = ref.read(bibleStudyLessonFormViewModelProvider);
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
    final String? id = widget.existingLesson?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this day?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref
        .read(bibleStudyLessonDeleteViewModelProvider(id).notifier)
        .delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingLesson != null;
    final bool isSaving = ref.watch(
      bibleStudyLessonFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          bibleStudyLessonDeleteViewModelProvider(
            widget.existingLesson!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Day ${widget.dayNumber}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Day Title (internal label, not shown to members)',
          controller: _title,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Devotional',
          controller: _body,
          maxLines: 8,
          hint: 'What the member reads first.',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Supporting Scripture (optional)',
          controller: _scriptureReference,
          hint: 'e.g. John 3:16 — shown as step 2, after the devotional.',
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
          label: isEditing ? 'Save Changes' : 'Add Day',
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
