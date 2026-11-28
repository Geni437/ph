import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../prophetic_seed/domain/entities/prophetic_seed_campaign.dart';
import '../providers/prophetic_seed_campaign_form_view_model.dart';

/// Embedded directly on `PropheticSeedAdminScreen` rather than a separate
/// route — `prophetic_seed_campaign` is a singleton row, same reasoning
/// as `ChurchInfoCard`.
class PropheticSeedCampaignCard extends ConsumerStatefulWidget {
  const PropheticSeedCampaignCard({required this.campaign, super.key});

  final PropheticSeedCampaign campaign;

  @override
  ConsumerState<PropheticSeedCampaignCard> createState() =>
      _PropheticSeedCampaignCardState();
}

class _PropheticSeedCampaignCardState
    extends ConsumerState<PropheticSeedCampaignCard> {
  late final TextEditingController _heroTitle = TextEditingController(
    text: widget.campaign.heroTitle,
  );
  late final TextEditingController _heroSubtitle = TextEditingController(
    text: widget.campaign.heroSubtitle,
  );
  late final TextEditingController _scriptureReference = TextEditingController(
    text: widget.campaign.themeScriptureReference,
  );
  late final TextEditingController _scriptureText = TextEditingController(
    text: widget.campaign.themeScriptureText,
  );
  late final TextEditingController _serviceDate = TextEditingController(
    text: widget.campaign.serviceDate ?? '',
  );
  late final TextEditingController _serviceTime = TextEditingController(
    text: widget.campaign.serviceTime ?? '',
  );
  String? _errorText;

  @override
  void dispose() {
    _heroTitle.dispose();
    _heroSubtitle.dispose();
    _scriptureReference.dispose();
    _scriptureText.dispose();
    _serviceDate.dispose();
    _serviceTime.dispose();
    super.dispose();
  }

  String? _orNull(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    final String heroTitle = _heroTitle.text.trim();
    final String heroSubtitle = _heroSubtitle.text.trim();
    final String scriptureReference = _scriptureReference.text.trim();
    final String scriptureText = _scriptureText.text.trim();
    if (heroTitle.isEmpty ||
        heroSubtitle.isEmpty ||
        scriptureReference.isEmpty ||
        scriptureText.isEmpty) {
      setState(
        () => _errorText =
            'Hero title/subtitle and theme scripture are required.',
      );
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'hero_title': heroTitle,
      'hero_subtitle': heroSubtitle,
      'theme_scripture_reference': scriptureReference,
      'theme_scripture_text': scriptureText,
      'service_date': _orNull(_serviceDate),
      'service_time': _orNull(_serviceTime),
    };

    final notifier = ref.read(
      propheticSeedCampaignFormViewModelProvider.notifier,
    );
    await notifier.save(data);

    if (!mounted) return;
    final state = ref.read(propheticSeedCampaignFormViewModelProvider);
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Campaign saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(
      propheticSeedCampaignFormViewModelProvider.select(
        (state) => state.isLoading,
      ),
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Prophetic Seed Campaign',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          PremiumTextField(label: 'Hero title', controller: _heroTitle),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(label: 'Hero subtitle', controller: _heroSubtitle),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Theme scripture reference',
            hint: 'e.g. Genesis 8:22 · KJV',
            controller: _scriptureReference,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Theme scripture text',
            controller: _scriptureText,
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Service date (optional)',
            hint: 'e.g. 1 January 2027',
            controller: _serviceDate,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Service time (optional)',
            hint: 'e.g. 09:00 — 12:00',
            controller: _serviceTime,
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
            label: 'Save',
            isLoading: isSaving,
            onPressed: isSaving ? null : _save,
          ),
        ],
      ),
    );
  }
}
