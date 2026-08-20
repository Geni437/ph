import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/admin_staff.dart';
import '../providers/admin_staff_provider.dart';
import '../providers/call_request_form_view_model.dart';

/// Self-contained request form: reason, preferred time, and an optional
/// "which admin" picker — same "owns its own field state" pattern
/// `DreamEntryForm`/`PrayerRequestForm` established.
class RequestCallForm extends ConsumerStatefulWidget {
  const RequestCallForm({required this.onSubmitted, super.key});

  final VoidCallback onSubmitted;

  @override
  ConsumerState<RequestCallForm> createState() => _RequestCallFormState();
}

class _RequestCallFormState extends ConsumerState<RequestCallForm> {
  final TextEditingController _reasonController = TextEditingController();
  DateTime? _preferredTime;
  String? _assignedAdminId;
  String? _errorText;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _errorText = 'Please share a reason for the call.');
      return;
    }
    if (_preferredTime == null) {
      setState(() => _errorText = 'Please choose a preferred date & time.');
      return;
    }
    setState(() => _errorText = null);

    final notifier = ref.read(callRequestFormViewModelProvider.notifier);
    await notifier.submit(
      preferredTime: _preferredTime!,
      reason: reason,
      assignedAdminId: _assignedAdminId,
    );

    if (!mounted) return;
    final state = ref.read(callRequestFormViewModelProvider);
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

    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<AdminStaff> admins = ref.watch(adminStaffProvider).value ?? const [];
    final bool isSubmitting = ref.watch(
      callRequestFormViewModelProvider.select((state) => state.isLoading),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Who would you like to speak with?', style: textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          initialValue: _assignedAdminId,
          decoration: const InputDecoration(
            hintText: 'No preference — any available admin',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<String?>(child: Text('No preference')),
            ...admins.map(
              (admin) => DropdownMenuItem<String?>(
                value: admin.id,
                child: Text(admin.displayName),
              ),
            ),
          ],
          onChanged: isSubmitting
              ? null
              : (value) => setState(() => _assignedAdminId = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Preferred date & time',
          value: _preferredTime,
          onChanged: (value) => setState(() => _preferredTime = value),
          firstDate: DateTime.now(),
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Reason for the call',
          hint: 'What would you like to talk about...',
          controller: _reasonController,
          maxLines: 4,
          errorText: _errorText,
          enabled: !isSubmitting,
        ),
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: 'Request Call',
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
