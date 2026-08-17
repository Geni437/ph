import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../church_hub/domain/entities/prayer_focus.dart';
import '../providers/prayer_focus_delete_view_model.dart';
import '../providers/prayer_focus_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class PrayerFocusAdminForm extends ConsumerStatefulWidget {
  const PrayerFocusAdminForm({
    required this.onSaved,
    this.existingFocus,
    super.key,
  });

  final PrayerFocus? existingFocus;
  final VoidCallback onSaved;

  @override
  ConsumerState<PrayerFocusAdminForm> createState() =>
      _PrayerFocusAdminFormState();
}

class _PrayerFocusAdminFormState extends ConsumerState<PrayerFocusAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingFocus?.title ?? '',
  );
  late final TextEditingController _body = TextEditingController(
    text: widget.existingFocus?.body ?? '',
  );

  late DateTime? _weekStart = widget.existingFocus?.weekStart;
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    final String body = _body.text.trim();
    final DateTime? weekStart = _weekStart;
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (body.isEmpty) {
      setState(() => _errorText = 'Body is required.');
      return;
    }
    if (weekStart == null) {
      setState(() => _errorText = 'Week start date is required.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'title': title,
      'body': body,
      'week_start':
          '${weekStart.year.toString().padLeft(4, '0')}-'
          '${weekStart.month.toString().padLeft(2, '0')}-'
          '${weekStart.day.toString().padLeft(2, '0')}',
    };

    final notifier = ref.read(prayerFocusFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingFocus?.id, data: data);

    if (!mounted) return;
    final state = ref.read(prayerFocusFormViewModelProvider);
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
    final String? id = widget.existingFocus?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this prayer focus?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(prayerFocusDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingFocus != null;
    final bool isSaving = ref.watch(
      prayerFocusFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          prayerFocusDeleteViewModelProvider(
            widget.existingFocus!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumDateTimeField(
          label: 'Week starting',
          value: _weekStart,
          includeTime: false,
          onChanged: (value) => setState(() => _weekStart = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Body', controller: _body, maxLines: 4),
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
