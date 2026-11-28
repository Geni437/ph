import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_toast.dart';

const String _seedReminderPrefsKey = 'prophetic_seed_reminder_set';

/// The "Programme" sheet from the My Prophetic Seed 2026 screen — date/
/// time come from the admin-editable `prophetic_seed_campaign` row
/// (falling back to `AppConfig`'s placeholders if the admin hasn't set
/// them yet), venue/streamed-on aren't part of that table yet so stay
/// hardcoded, plus a standalone reminder toggle and an "add to calendar"
/// stub. Deliberately not wired to the full multi-service reminder/
/// schedule system described elsewhere — this is its own simple,
/// locally-persisted flag scoped to this one campaign.
void showSeedProgrammeSheet(
  BuildContext context, {
  String? serviceDate,
  String? serviceTime,
}) {
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _SeedProgrammeSheet(
        serviceDate: serviceDate,
        serviceTime: serviceTime,
      ),
    ),
  );
}

class _SeedProgrammeSheet extends StatefulWidget {
  const _SeedProgrammeSheet({this.serviceDate, this.serviceTime});

  final String? serviceDate;
  final String? serviceTime;

  @override
  State<_SeedProgrammeSheet> createState() => _SeedProgrammeSheetState();
}

class _SeedProgrammeSheetState extends State<_SeedProgrammeSheet> {
  bool _reminderSet = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _reminderSet = prefs.getBool(_seedReminderPrefsKey) ?? false;
      _loaded = true;
    });
  }

  Future<void> _toggleReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final bool next = !_reminderSet;
    await prefs.setBool(_seedReminderPrefsKey, next);
    if (!mounted) return;
    setState(() => _reminderSet = next);
    showPremiumToast(
      context,
      next ? "We'll remind you before the service" : 'Reminder off',
    );
  }

  @override
  Widget build(BuildContext context) {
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
              'PROGRAMME',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'My Prophetic Seed 2026',
              style: GoogleFonts.fraunces(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _DetailRow(
              icon: LucideIcons.calendar,
              label: 'Date',
              value: widget.serviceDate ?? AppConfig.propheticSeedServiceDate,
            ),
            _DetailRow(
              icon: LucideIcons.clock,
              label: 'Time',
              value: widget.serviceTime ?? AppConfig.propheticSeedServiceTime,
            ),
            const _DetailRow(icon: LucideIcons.mapPin, label: 'Venue', value: 'Windhoek North'),
            const _DetailRow(icon: LucideIcons.tv, label: 'Streamed on', value: 'YouTube & Facebook', showDivider: false),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: PremiumButton(
                    label: _reminderSet ? 'Reminder set' : 'Remind me',
                    onPressed: _loaded ? _toggleReminder : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PremiumButton(
                    label: 'Add to calendar',
                    variant: PremiumButtonVariant.tertiary,
                    onPressed: () => showPremiumToast(context, 'Added to your calendar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.navyBorderOnRaised))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.gold),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.darkTextOnRaised,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
