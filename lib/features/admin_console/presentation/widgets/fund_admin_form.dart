import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/admin_confirm_dialog.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_date_time_field.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../giving/domain/entities/fund.dart';
import '../providers/fund_delete_view_model.dart';
import '../providers/fund_form_view_model.dart';

/// Owns its own field state and calls [onSaved] rather than navigating
/// itself, the same screen/widget split every prior admin form used.
/// Setting a goal amount is what turns a plain giving category into a
/// goal-tracked campaign (see `Fund.isCampaign`) — everything else about
/// the fund works identically either way.
class FundAdminForm extends ConsumerStatefulWidget {
  const FundAdminForm({required this.onSaved, this.existingFund, super.key});

  final Fund? existingFund;
  final VoidCallback onSaved;

  @override
  ConsumerState<FundAdminForm> createState() => _FundAdminFormState();
}

class _FundAdminFormState extends ConsumerState<FundAdminForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existingFund?.name ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.existingFund?.description ?? '',
  );
  late final TextEditingController _sortOrder = TextEditingController(
    text: (widget.existingFund?.sortOrder ?? 0).toString(),
  );
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.existingFund?.imageUrl ?? '',
  );
  late final TextEditingController _goalAmount = TextEditingController(
    text: widget.existingFund?.goalAmountCents == null
        ? ''
        : (widget.existingFund!.goalAmountCents! / 100).toStringAsFixed(2),
  );

  late bool _isActive = widget.existingFund?.isActive ?? true;
  late DateTime? _campaignEndsAt = widget.existingFund?.campaignEndsAt;
  String? _errorText;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _sortOrder.dispose();
    _imageUrl.dispose();
    _goalAmount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Name is required.');
      return;
    }
    final String goalText = _goalAmount.text.trim();
    final double? goalDollars = goalText.isEmpty
        ? null
        : double.tryParse(goalText);
    if (goalText.isNotEmpty && goalDollars == null) {
      setState(() => _errorText = 'Goal amount must be a number.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'name': name,
      'description': _description.text.trim().isEmpty
          ? null
          : _description.text.trim(),
      'image_url': _imageUrl.text.trim().isEmpty ? null : _imageUrl.text.trim(),
      'is_active': _isActive,
      'sort_order': int.tryParse(_sortOrder.text.trim()) ?? 0,
      'goal_amount_cents': goalDollars == null
          ? null
          : (goalDollars * 100).round(),
      'campaign_ends_at': _campaignEndsAt?.toIso8601String(),
    };

    final notifier = ref.read(fundFormViewModelProvider.notifier);
    await notifier.save(id: widget.existingFund?.id, data: data);

    if (!mounted) return;
    final state = ref.read(fundFormViewModelProvider);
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
    final String? id = widget.existingFund?.id;
    if (id == null) return;
    final bool confirmed = await showAdminConfirmDialog(
      context,
      title: 'Delete this fund?',
      message:
          'Members will no longer be able to give toward it. Past gifts are '
          'kept. This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    await ref.read(fundDeleteViewModelProvider(id).notifier).delete();
    if (!mounted) return;
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.existingFund != null;
    final bool isSaving = ref.watch(
      fundFormViewModelProvider.select((state) => state.isLoading),
    );
    final bool isDeleting =
        isEditing &&
        ref.watch(
          fundDeleteViewModelProvider(
            widget.existingFund!.id,
          ).select((state) => state.isLoading),
        );
    final bool isBusy = isSaving || isDeleting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PremiumTextField(label: 'Name', controller: _name),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Description (optional)',
          controller: _description,
          maxLines: 3,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumTextField(
          label: 'Sort Order',
          controller: _sortOrder,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumImagePickerField(
          label: 'Cover Image (optional)',
          controller: _imageUrl,
          storageFolder: 'funds',
        ),
        const SizedBox(height: AppSpacing.lg),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Active'),
          value: _isActive,
          onChanged: (value) => setState(() => _isActive = value),
        ),
        const Divider(height: AppSpacing.xl),
        Text('Campaign (optional)', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Set a goal to show this fund as a goal-tracked campaign instead '
          'of a plain giving category.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumTextField(
          label: 'Goal amount in dollars (optional)',
          controller: _goalAmount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          hint: 'e.g. 5000',
        ),
        const SizedBox(height: AppSpacing.lg),
        PremiumDateTimeField(
          label: 'Campaign ends at (optional)',
          value: _campaignEndsAt,
          onChanged: (value) => setState(() => _campaignEndsAt = value),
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
