import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_toggle.dart';

class _Translation {
  _Translation({required this.code, required this.name, required this.sizeLabel, required this.mb});

  final String code;
  final String name;
  final String sizeLabel;
  final double mb;
  double progress = -1; // -1 = not downloading/downloaded
  bool downloaded = false;
}

/// Offline Bibles — per design-handoff/DESIGN_SPEC.md §5.7: a storage
/// bar, the on-device KJV card (text/audio toggles), a download list for
/// WEB/ASV/BBE, and a Wi-Fi-only toggle.
///
/// This screen's download/removal flow is fully interactive but
/// simulated locally (no real file is fetched) — the same fidelity
/// level as the reference prototype itself, which mocks progress with a
/// timer rather than a real download. Wiring this to real per-
/// translation downloads is a larger follow-up (today's scripture cache
/// has no translation dimension yet).
class OfflineBiblesScreen extends StatefulWidget {
  const OfflineBiblesScreen({super.key});

  @override
  State<OfflineBiblesScreen> createState() => _OfflineBiblesScreenState();
}

class _OfflineBiblesScreenState extends State<OfflineBiblesScreen> {
  bool _kjvText = true;
  bool _kjvAudio = true;
  bool _wifiOnly = true;
  Timer? _timer;

  final List<_Translation> _available = [
    _Translation(code: 'WEB', name: 'World English Bible', sizeLabel: 'Text 4.3 MB · Audio 172 MB', mb: 176),
    _Translation(code: 'ASV', name: 'American Standard Version', sizeLabel: 'Text 4.4 MB', mb: 4.4),
    _Translation(code: 'BBE', name: 'Bible in Basic English', sizeLabel: 'Text 4.1 MB', mb: 4.1),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startDownload(_Translation t) {
    setState(() => t.progress = 0);
    _timer ??= Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted) return;
      bool changed = false;
      for (final item in _available) {
        if (item.progress >= 0 && item.progress < 100) {
          item.progress = (item.progress + 14).clamp(0, 100);
          if (item.progress >= 100) item.downloaded = true;
          changed = true;
        }
      }
      if (changed) setState(() {});
    });
  }

  void _cancelOrRemove(_Translation t) {
    setState(() {
      t
        ..progress = -1
        ..downloaded = false;
    });
  }

  double get _usedMb =>
      (_kjvText ? 4.5 : 0) +
      (_kjvAudio ? 180 : 0) +
      _available.where((t) => t.downloaded).fold(0, (sum, t) => sum + t.mb);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back to Bible',
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      'Offline Bibles',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StorageCard(usedMb: _usedMb),
                      const SizedBox(height: AppSpacing.xl),
                      const _SectionLabel('On this phone'),
                      const SizedBox(height: AppSpacing.sm),
                      _OnDeviceCard(
                        textOn: _kjvText,
                        audioOn: _kjvAudio,
                        onToggleText: () => setState(() => _kjvText = !_kjvText),
                        onToggleAudio: () => setState(() => _kjvAudio = !_kjvAudio),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const _SectionLabel('Available to download'),
                      const SizedBox(height: AppSpacing.sm),
                      for (final t in _available) ...[
                        _DownloadTile(
                          translation: t,
                          onDownload: () => _startDownload(t),
                          onCancel: () => _cancelOrRemove(t),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      _WifiToggleRow(
                        value: _wifiOnly,
                        onChanged: (v) => setState(() => _wifiOnly = v),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
        fontWeight: FontWeight.w800,
        fontSize: 13,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.usedMb});

  final double usedMb;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double fraction = (usedMb / 1024).clamp(0.02, 1.0);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Storage used',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${usedMb.toStringAsFixed(1)} MB of 1 GB',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadii.smRadius,
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: scheme.outlineVariant,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Downloaded Bibles work with no data or signal — read and listen anywhere.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnDeviceCard extends StatelessWidget {
  const _OnDeviceCard({
    required this.textOn,
    required this.audioOn,
    required this.onToggleText,
    required this.onToggleAudio,
  });

  final bool textOn;
  final bool audioOn;
  final VoidCallback onToggleText;
  final VoidCallback onToggleAudio;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: AppRadii.thumbRadius,
                  border: Border.all(color: scheme.primary.withValues(alpha: 0.45)),
                ),
                child: Text(
                  'KJV',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.tertiary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'King James Version',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Ready offline',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: scheme.outlineVariant),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Text', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text('4.5 MB', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
              PremiumToggle(value: textOn, onChanged: (_) => onToggleText()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Audio Bible', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text('180 MB · all 66 books', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
              PremiumToggle(value: audioOn, onChanged: (_) => onToggleAudio()),
            ],
          ),
        ],
      ),
    );
  }
}

class _DownloadTile extends StatelessWidget {
  const _DownloadTile({
    required this.translation,
    required this.onDownload,
    required this.onCancel,
  });

  final _Translation translation;
  final VoidCallback onDownload;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool downloading = translation.progress >= 0 && translation.progress < 100;
    final bool done = translation.downloaded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: AppRadii.thumbRadius,
                ),
                child: Text(
                  translation.code,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      translation.name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      downloading
                          ? 'Downloading… ${translation.progress.round()}%'
                          : done
                              ? 'Ready offline'
                              : translation.sizeLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: done ? AppColors.success : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _DownloadButton(
                downloading: downloading,
                done: done,
                onTap: downloading || done ? onCancel : onDownload,
              ),
            ],
          ),
          if (downloading) ...[
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: AppRadii.smRadius,
              child: LinearProgressIndicator(
                value: translation.progress / 100,
                minHeight: 4,
                backgroundColor: scheme.outlineVariant,
                color: scheme.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({required this.downloading, required this.done, required this.onTap});

  final bool downloading;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String label = downloading ? 'Cancel' : (done ? 'Remove' : 'Download');
    final bool gold = !downloading && !done;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillRadius,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: gold ? scheme.primary : Colors.transparent,
          borderRadius: AppRadii.pillRadius,
          border: gold ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: gold ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _WifiToggleRow extends StatelessWidget {
  const _WifiToggleRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Download on Wi-Fi only', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text('Saves your mobile data', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          PremiumToggle(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
