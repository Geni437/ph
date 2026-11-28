import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_toggle.dart';
import '../providers/prophetic_seed_prayer_controller.dart';

/// The "Prayer Request" sheet from the My Prophetic Seed 2026 screen —
/// category + free text, submitted via [PropheticSeedPrayerController]
/// (see migration 00067). Returns `true` to the caller when a prayer was
/// actually submitted, so the Prayer tile can flip to its "sent" state.
Future<bool> showPrayerRequestSheet(BuildContext context) async {
  final bool? submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _PrayerRequestSheet(),
  );
  return submitted ?? false;
}

class _PrayerRequestSheet extends ConsumerStatefulWidget {
  const _PrayerRequestSheet();

  @override
  ConsumerState<_PrayerRequestSheet> createState() => _PrayerRequestSheetState();
}

class _PrayerRequestSheetState extends ConsumerState<_PrayerRequestSheet> {
  PropheticSeedPrayerCategory _category = PropheticSeedPrayerCategory.family;
  bool _keepPrivate = true;
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(propheticSeedPrayerControllerProvider);
    final bool submitted = state.status == PropheticSeedPrayerStatus.submitted;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.sm),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        decoration: BoxDecoration(
          color: AppColors.navySurfaceRaised,
          borderRadius: AppRadii.xlRadius,
          border: Border.all(color: AppColors.navyBorderRaised),
        ),
        child: submitted ? const _SuccessContent() : _FormContent(
          category: _category,
          keepPrivate: _keepPrivate,
          textController: _textController,
          isSubmitting: state.status == PropheticSeedPrayerStatus.submitting,
          errorMessage: state.errorMessage,
          onCategoryChanged: (c) => setState(() => _category = c),
          onPrivacyChanged: (v) => setState(() => _keepPrivate = v),
          onSubmit: () async {
            final bool ok = await ref
                .read(propheticSeedPrayerControllerProvider.notifier)
                .submit(
                  category: _category,
                  prayerText: _textController.text,
                  keepPrivate: _keepPrivate,
                );
            if (ok && context.mounted) setState(() {});
          },
        ),
      ),
    );
  }
}

class _FormContent extends StatefulWidget {
  const _FormContent({
    required this.category,
    required this.keepPrivate,
    required this.textController,
    required this.isSubmitting,
    required this.errorMessage,
    required this.onCategoryChanged,
    required this.onPrivacyChanged,
    required this.onSubmit,
  });

  final PropheticSeedPrayerCategory category;
  final bool keepPrivate;
  final TextEditingController textController;
  final bool isSubmitting;
  final String? errorMessage;
  final ValueChanged<PropheticSeedPrayerCategory> onCategoryChanged;
  final ValueChanged<bool> onPrivacyChanged;
  final VoidCallback onSubmit;

  @override
  State<_FormContent> createState() => _FormContentState();
}

class _FormContentState extends State<_FormContent> {
  @override
  void initState() {
    super.initState();
    widget.textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.textController.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final int length = widget.textController.text.length;
    final bool canSubmit =
        widget.textController.text.trim().length >= 10 && !widget.isSubmitting;

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: const BoxDecoration(
                color: AppColors.navyBorderOnRaised,
                borderRadius: AppRadii.pillRadius,
              ),
            ),
          ),
          Text(
            'PRAYER REQUEST · 2027',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.gold,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'What are you believing God for in 2027?',
            style: GoogleFonts.fraunces(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final c in PropheticSeedPrayerCategory.values)
                _CategoryChip(
                  label: c.label,
                  selected: c == widget.category,
                  onTap: () => widget.onCategoryChanged(c),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Your prayer',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: widget.textController,
            maxLines: 5,
            maxLength: 500,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Write your prayer for the new year…',
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.darkTextOnRaised,
              ),
              counterText: '$length / 500',
              counterStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.darkTextOnRaised,
              ),
              filled: true,
              fillColor: AppColors.navySurface,
              border: const OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: BorderSide(color: AppColors.navyBorderOnRaised),
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: AppRadii.inputRadius,
                borderSide: BorderSide(color: AppColors.navyBorderOnRaised),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Keep it private',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Only the prayer team will see it',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.darkTextOnRaised,
                      ),
                    ),
                  ],
                ),
              ),
              PremiumToggle(value: widget.keepPrivate, onChanged: widget.onPrivacyChanged),
            ],
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              widget.errorMessage!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          PremiumButton(
            label: 'Submit my prayer',
            isLoading: widget.isSubmitting,
            onPressed: canSubmit ? widget.onSubmit : null,
          ),
        ],
      ),
    );
  }
}

class _SuccessContent extends StatelessWidget {
  const _SuccessContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: AppColors.navySurfaceWarm,
            shape: BoxShape.circle,
          ),
          child: const Icon(LucideIcons.check, color: AppColors.success, size: 32),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Your prayer has been received',
          textAlign: TextAlign.center,
          style: GoogleFonts.fraunces(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Your prayer for 2027 is with the prayer team. '
          'We stand with you in agreement.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.darkTextOnRaised,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        PremiumButton(
          label: 'Done',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.gold : AppColors.navySurface,
          borderRadius: AppRadii.pillRadius,
          border: selected ? null : Border.all(color: AppColors.navyBorderOnRaised),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.onGold : Colors.white,
          ),
        ),
      ),
    );
  }
}
