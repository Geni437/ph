import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../church_hub/domain/entities/daily_content.dart';
import '../providers/daily_content_delete_view_model.dart';
import '../providers/daily_content_form_view_model.dart';

/// One form for both the daily verse and the daily prophetic declaration
/// — [DailyContentKind] is just a field on the same table/entity, not a
/// separate content type. Owns its own field state and calls [onSaved]
/// rather than navigating itself, the same screen/widget split every
/// prior admin form used.
class DailyContentAdminForm extends ConsumerStatefulWidget {
  const DailyContentAdminForm({
    required this.onSaved,
    this.existingContent,
    super.key,
  });

  final DailyContent? existingContent;
  final VoidCallback onSaved;

  @override
  ConsumerState<DailyContentAdminForm> createState() =>
      _DailyContentAdminFormState();
}

class _DailyContentAdminFormState
    extends ConsumerState<DailyContentAdminForm> {
  late final TextEditingController _body = TextEditingController(
    text: widget.existingContent?.body ?? '',
  );
  late final TextEditingController _reference = TextEditingController(
    text: widget.existingContent?.reference ?? '',
  );

  late DailyContentKind _kind =
      widget.existingContent?.kind ?? DailyContentKind.verse;
  late DateTime? _contentDate = widget.existingContent?.contentDate;
  String? _errorText;

  @override
  void dispose() {
    _body.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String body = _body.text.trim();
    final DateTime? contentDate = _contentDate;
    if (body.isEmpty) {
      setState(() => _errorText = 'Body is required.');
      return;
    }
    if (contentDate == null) {
      setState(() => _errorText = 'Date is required.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'kind': _kind.name,
      'content_date':
          '${contentDate.year.toString().padLeft(4, '0')}-'
          '${contentDate.month.toString().padLeft(2, '0')}-'
          '${contentDate.day.toString().padLeft(2, '0')}',
      'body': body,
      'reference': _reference.text.trim().isEmpty
          ? null
          : _reference.text.trim(),
    };

    final notifier = ref.read(dailyContentFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingContent?.id, data: data);

    if (!mounted) return;
    final state = ref.read(dailyContentFormViewModelProvider);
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
    final String? id = widget.existingContent?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this entry?',
      message: 'This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(dailyContentDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingContent != null;
    final bool isSaving = ref.watch(
      dailyContentFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          dailyContentDeleteViewModelProvider(
            widget.existingContent!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<DailyContentKind>(
          initialValue: _kind,
          decoration: const InputDecoration(labelText: 'Kind'),
          items: const [
            DropdownMenuItem(
              value: DailyContentKind.verse,
              child: Text('Daily Verse'),
            ),
            DropdownMenuItem(
              value: DailyContentKind.declaration,
              child: Text('Prophetic Declaration'),
            ),
          ],
          onChanged: (value) => setState(() => _kind = value!),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Date',
          value: _contentDate,
          includeTime: false,
          onChanged: (value) => setState(() => _contentDate = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Body', controller: _body, maxLines: 4),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Reference (optional)',
          controller: _reference,
          hint: 'e.g. John 3:16',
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
