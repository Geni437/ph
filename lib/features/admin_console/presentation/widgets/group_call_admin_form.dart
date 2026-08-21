import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import '../../../live_calls/domain/entities/group_call.dart';
import '../../../live_calls/presentation/providers/group_call_cancel_view_model.dart';
import '../../../live_calls/presentation/providers/group_call_form_view_model.dart';
import '../../domain/group_call_prefill.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, same screen/widget split every prior admin form uses.
/// [prefill] only applies when creating (i.e. [existingGroupCall] is
/// null) — it seeds the title/description when an admin converts a
/// pending 1-on-1 request into a group session.
class GroupCallAdminForm extends ConsumerStatefulWidget {
  const GroupCallAdminForm({
    required this.onSaved,
    this.existingGroupCall,
    this.prefill,
    super.key,
  });

  final GroupCall? existingGroupCall;
  final GroupCallPrefill? prefill;
  final VoidCallback onSaved;

  @override
  ConsumerState<GroupCallAdminForm> createState() => _GroupCallAdminFormState();
}

class _GroupCallAdminFormState extends ConsumerState<GroupCallAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingGroupCall?.title ?? widget.prefill?.title ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingGroupCall?.description ?? widget.prefill?.description ?? '',
  );
  late final TextEditingController _maxParticipants = TextEditingController(
    text: widget.existingGroupCall?.maxParticipants?.toString() ?? '',
  );
  late DateTime? _scheduledTime = widget.existingGroupCall?.scheduledTime;
  late bool _isOpen = widget.existingGroupCall?.isOpen ?? false;
  String? _errorText;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _maxParticipants.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Title is required.');
      return;
    }
    if (_scheduledTime == null) {
      setState(() => _errorText = 'Please choose a date & time.');
      return;
    }
    setState(() => _errorText = null);

    final String maxParticipantsText = _maxParticipants.text.trim();
    final data = <String, dynamic>{
      'title': title,
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'scheduled_time': _scheduledTime!.toUtc().toIso8601String(),
      'max_participants': maxParticipantsText.isEmpty ? null : int.tryParse(maxParticipantsText),
      'is_open': _isOpen,
      if (widget.existingGroupCall == null) 'created_by': ref.read(currentUserIdProvider),
    };

    final notifier = ref.read(groupCallFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingGroupCall?.id, data: data);

    if (!mounted) return;
    final state = ref.read(groupCallFormViewModelProvider);
    if (state.hasError) {
      final Object error = state.error!;
      final String failureText = error is Failure
          ? failureMessage(error)
          : 'Something went wrong. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureText)));
      return;
    }
    widget.onSaved();
  }

  Future<void> _confirmCancel() async {
    final String? id = widget.existingGroupCall?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Cancel this session?',
      message: 'Participants will see this session as cancelled.',
      confirmLabel: 'Cancel Session',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(groupCallCancelViewModelProvider(id).notifier).cancel();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingGroupCall != null;
    final bool isSaving = ref.watch(
      groupCallFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isCancelling =
        isEditing &&
        ref.watch(
          groupCallCancelViewModelProvider(
            widget.existingGroupCall!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isCancelling;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title, enabled: !isBusy),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Date & time',
          value: _scheduledTime,
          onChanged: (value) => setState(() => _scheduledTime = value),
          firstDate: DateTime.now(),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 4,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Max participants (optional)',
          controller: _maxParticipants,
          keyboardType: TextInputType.number,
          enabled: !isBusy,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Open session'),
          subtitle: const Text(
            'Members can join instantly. Off = they must request to join and you approve.',
          ),
          value: _isOpen,
          onChanged: isBusy ? null : (value) => setState(() => _isOpen = value),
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
          label: isEditing ? 'Save Changes' : 'Create Session',
          isLoading: isSaving,
          onPressed: isBusy ? null : _save,
        ),
        if (isEditing) ...[
          const SizedBox(height: AppSpacing.md),
          PremiumButton(
            label: 'Cancel Session',
            variant: PremiumButtonVariant.tertiary,
            isLoading: isCancelling,
            onPressed: isBusy ? null : _confirmCancel,
          ),
        ],
      ],
    );
  }
}
