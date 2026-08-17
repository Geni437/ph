import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../domain/entities/app_notification.dart';
import '../providers/notification_delete_view_model.dart';
import '../providers/notification_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
class NotificationAdminForm extends ConsumerStatefulWidget {
  const NotificationAdminForm({
    required this.onSaved,
    this.existingNotification,
    super.key,
  });

  final AppNotification? existingNotification;
  final VoidCallback onSaved;

  @override
  ConsumerState<NotificationAdminForm> createState() =>
      _NotificationAdminFormState();
}

class _NotificationAdminFormState extends ConsumerState<NotificationAdminForm> {
  late final TextEditingController _title = TextEditingController(
    text: widget.existingNotification?.title ?? '',
  );
  late final TextEditingController _body = TextEditingController(
    text: widget.existingNotification?.body ?? '',
  );

  late UserRole? _targetRole = widget.existingNotification?.targetRole;
  late DateTime _scheduledFor =
      widget.existingNotification?.scheduledFor ?? DateTime.now();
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
      'title': title,
      'body': body,
      'target_role': _targetRole?.name,
      'scheduled_for': _scheduledFor.toIso8601String(),
    };

    final notifier = ref.read(notificationFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingNotification?.id, data: data);

    if (!mounted) return;
    final state = ref.read(notificationFormViewModelProvider);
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
    final String? id = widget.existingNotification?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this notification?',
      message: widget.existingNotification!.isSent
          ? 'This removes it from every member who already received it. '
              'This cannot be undone.'
          : 'This cancels it before it goes out. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(notificationDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingNotification != null;
    final bool isSaving = ref.watch(
      notificationFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          notificationDeleteViewModelProvider(
            widget.existingNotification!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Title', controller: _title),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(label: 'Body', controller: _body, maxLines: 4),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<UserRole?>(
          initialValue: _targetRole,
          decoration: const InputDecoration(labelText: 'Audience'),
          items: const [
            DropdownMenuItem(child: Text('Everyone')),
            DropdownMenuItem(value: UserRole.member, child: Text('Members')),
            DropdownMenuItem(value: UserRole.admin, child: Text('Admins')),
          ],
          onChanged: (value) => setState(() => _targetRole = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Send at',
          value: _scheduledFor,
          onChanged: (value) => setState(() => _scheduledFor = value),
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
          label: isEditing ? 'Save Changes' : 'Schedule',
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
