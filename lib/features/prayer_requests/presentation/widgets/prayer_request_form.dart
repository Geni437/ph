import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../ministries/domain/entities/ministry.dart';
import '../../../ministries/presentation/providers/ministries_provider.dart';
import '../providers/submit_prayer_request_view_model.dart';

/// The submission form: a message, an anonymous toggle, and an optional
/// ministry tag. Self-contained — owns its own field state and submit
/// handling, the same "form widget reports its own result via a
/// SnackBar" pattern `GivingScreen`'s submit flow uses.
class PrayerRequestForm extends ConsumerStatefulWidget {
  const PrayerRequestForm({super.key});

  @override
  ConsumerState<PrayerRequestForm> createState() => _PrayerRequestFormState();
}

class _PrayerRequestFormState extends ConsumerState<PrayerRequestForm> {
  final TextEditingController _messageController = TextEditingController();
  bool _isAnonymous = false;
  String? _selectedMinistryId;
  String? _errorText;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _errorText = 'Please write your prayer request.');
      return;
    }
    setState(() => _errorText = null);

    final notifier = ref.read(submitPrayerRequestViewModelProvider.notifier);
    await notifier.submit(
      message: message,
      isAnonymous: _isAnonymous,
      ministryId: _selectedMinistryId,
    );

    if (!mounted) return;
    final state = ref.read(submitPrayerRequestViewModelProvider);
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

    _messageController.clear();
    setState(() {
      _isAnonymous = false;
      _selectedMinistryId = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your prayer request has been submitted.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<Ministry> ministries =
        ref.watch(ministriesProvider).value ?? const [];
    final bool isSubmitting = ref.watch(
      submitPrayerRequestViewModelProvider.select((state) => state.isLoading),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(
          label: 'Your prayer request',
          hint: "Share what's on your heart...",
          controller: _messageController,
          maxLines: 5,
          errorText: _errorText,
          enabled: !isSubmitting,
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Submit anonymously', style: textTheme.titleSmall),
          value: _isAnonymous,
          onChanged: isSubmitting
              ? null
              : (value) => setState(() => _isAnonymous = value),
        ),
        if (ministries.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text('Tag a ministry (optional)', style: textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ministries.length + 1,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ChoiceChip(
                    label: const Text('None'),
                    selected: _selectedMinistryId == null,
                    onSelected: isSubmitting
                        ? null
                        : (_) => setState(() => _selectedMinistryId = null),
                  );
                }
                final Ministry ministry = ministries[index - 1];
                return ChoiceChip(
                  label: Text(ministry.name),
                  selected: _selectedMinistryId == ministry.id,
                  onSelected: isSubmitting
                      ? null
                      : (_) => setState(() => _selectedMinistryId = ministry.id),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        PremiumButton(
          label: 'Submit',
          isLoading: isSubmitting,
          onPressed: isSubmitting ? null : _submit,
        ),
      ],
    );
  }
}
