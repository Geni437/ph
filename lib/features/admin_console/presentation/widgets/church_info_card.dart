import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_image_picker_field.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/church_settings.dart';
import '../providers/church_settings_form_view_model.dart';

/// Embedded directly on the Settings screen rather than a separate
/// route — `church_settings` is a singleton row, so there's no "list of
/// churches" to navigate between, just one info form to edit.
class ChurchInfoCard extends ConsumerStatefulWidget {
  const ChurchInfoCard({required this.settings, super.key});

  final ChurchSettings settings;

  @override
  ConsumerState<ChurchInfoCard> createState() => _ChurchInfoCardState();
}

class _ChurchInfoCardState extends ConsumerState<ChurchInfoCard> {
  late final TextEditingController _churchName = TextEditingController(
    text: widget.settings.churchName,
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.settings.address ?? '',
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.settings.phone ?? '',
  );
  late final TextEditingController _email = TextEditingController(
    text: widget.settings.email ?? '',
  );
  late final TextEditingController _websiteUrl = TextEditingController(
    text: widget.settings.websiteUrl ?? '',
  );
  late final TextEditingController _facebookUrl = TextEditingController(
    text: widget.settings.facebookUrl ?? '',
  );
  late final TextEditingController _instagramUrl = TextEditingController(
    text: widget.settings.instagramUrl ?? '',
  );
  late final TextEditingController _youtubeUrl = TextEditingController(
    text: widget.settings.youtubeUrl ?? '',
  );
  late final TextEditingController _aboutText = TextEditingController(
    text: widget.settings.aboutText ?? '',
  );
  late final TextEditingController _logoUrl = TextEditingController(
    text: widget.settings.logoUrl ?? '',
  );
  String? _errorText;

  @override
  void dispose() {
    _churchName.dispose();
    _address.dispose();
    _phone.dispose();
    _email.dispose();
    _websiteUrl.dispose();
    _facebookUrl.dispose();
    _instagramUrl.dispose();
    _youtubeUrl.dispose();
    _aboutText.dispose();
    _logoUrl.dispose();
    super.dispose();
  }

  String? _orNull(TextEditingController controller) {
    final String value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    final String churchName = _churchName.text.trim();
    if (churchName.isEmpty) {
      setState(() => _errorText = 'Church name is required.');
      return;
    }
    setState(() => _errorText = null);

    final data = <String, dynamic>{
      'church_name': churchName,
      'address': _orNull(_address),
      'phone': _orNull(_phone),
      'email': _orNull(_email),
      'website_url': _orNull(_websiteUrl),
      'facebook_url': _orNull(_facebookUrl),
      'instagram_url': _orNull(_instagramUrl),
      'youtube_url': _orNull(_youtubeUrl),
      'about_text': _orNull(_aboutText),
      'logo_url': _orNull(_logoUrl),
    };

    final notifier = ref.read(churchSettingsFormViewModelProvider.notifier);
    await notifier.save(data);

    if (!mounted) return;
    final state = ref.read(churchSettingsFormViewModelProvider);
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
    ).showSnackBar(const SnackBar(content: Text('Church info saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(
      churchSettingsFormViewModelProvider.select((state) => state.isLoading),
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Church Info', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          PremiumTextField(label: 'Church Name', controller: _churchName),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Address (optional)',
            controller: _address,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(label: 'Phone (optional)', controller: _phone),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(label: 'Email (optional)', controller: _email),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Website (optional)',
            controller: _websiteUrl,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Facebook (optional)',
            controller: _facebookUrl,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'Instagram (optional)',
            controller: _instagramUrl,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'YouTube (optional)',
            controller: _youtubeUrl,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumTextField(
            label: 'About (optional)',
            controller: _aboutText,
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumImagePickerField(
            label: 'Logo (optional)',
            controller: _logoUrl,
            storageFolder: 'church-settings',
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
