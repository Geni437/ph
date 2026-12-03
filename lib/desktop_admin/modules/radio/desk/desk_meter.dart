import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../features/radio_desk/data/radio_desk_protocol.dart';
import '../../../../features/radio_desk/presentation/providers/radio_desk_controller.dart';

const List<FontFeature> deskTabular = [FontFeature.tabularFigures()];

/// The desk's meters, about 10 a second. Only the meters listen, so the rest
/// of the desk doesn't rebuild with them.
class DeskMetersBuilder extends ConsumerWidget {
  const DeskMetersBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, DeskMeters meters) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Stream<DeskMeters> stream = ref.watch(radioDeskControllerProvider.notifier).meters;
    return StreamBuilder<DeskMeters>(
      stream: stream,
      initialData: const DeskMeters(),
      builder: (context, snapshot) => builder(context, snapshot.data ?? const DeskMeters()),
    );
  }
}

/// A broadcast-style LED meter, bottom to top: green to -18 dB, amber to -6,
/// red above, with a peak marker (the Radio's 28-segment style).
class DeskMeter extends StatelessWidget {
  const DeskMeter({required this.rmsDb, required this.peakDb, this.label = 'Level', this.width = 10, super.key});

  final double? rmsDb;
  final double? peakDb;
  final String label;
  final double width;

  static const int segments = 28;
  static const double floor = -60;

  static double fraction(double? db) => db == null ? 0 : ((db - floor) / -floor).clamp(0.0, 1.0);

  static Color segmentColor(int i) {
    final double db = floor + (i + 1) / segments * -floor;
    if (db > -6) return AppColors.tallyProgram;
    if (db > -18) return AppColors.studioWarn;
    return AppColors.tallyPreview;
  }

  @override
  Widget build(BuildContext context) {
    final int lit = (fraction(rmsDb) * segments).round();
    final int peak = (fraction(peakDb) * segments).round() - 1;
    final bool hearing = (peakDb ?? -100) > -50;
    return Semantics(
      label: label,
      value: hearing ? '${peakDb!.round()} decibels' : 'silent',
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = segments - 1; i >= 0; i--) ...[
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1.5),
                    color: segmentColor(i).withValues(alpha: i < lit || i == peak ? 1 : 0.16),
                  ),
                ),
              ),
              if (i > 0) const SizedBox(height: 1.5),
            ],
          ],
        ),
      ),
    );
  }
}

/// How hard a compressor or limiter is working: a bar that grows from the
/// right, and the dB.
class GainReductionMeter extends StatelessWidget {
  const GainReductionMeter({required this.db, this.label = 'Gain reduction', super.key});

  /// Zero or negative.
  final double db;
  final String label;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final double amount = (-db / 20).clamp(0.0, 1.0);
    return Semantics(
      label: label,
      value: '${db.toStringAsFixed(1)} decibels',
      child: Row(
        children: [
          Text(label, style: text.bodySmall?.copyWith(color: AppColors.studioMuted)),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 8,
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(color: AppColors.studioGround, borderRadius: BorderRadius.circular(4)),
              child: FractionallySizedBox(
                widthFactor: amount,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.studioWarn, borderRadius: BorderRadius.circular(4)),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 52,
            child: Text(
              '${db.abs() < 0.05 ? '0.0' : db.toStringAsFixed(1)} dB',
              textAlign: TextAlign.right,
              style: text.bodySmall?.copyWith(color: AppColors.studioInk, fontFeatures: deskTabular),
            ),
          ),
        ],
      ),
    );
  }
}
