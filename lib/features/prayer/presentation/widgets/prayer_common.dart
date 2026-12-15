import 'package:flutter/material.dart';

import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../domain/entities/prayer_request.dart';

const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "Just now", "3h ago", "Yesterday", "4 days ago", then "12 Dec".
String prayerTimeAgo(DateTime at, {DateTime? now}) {
  final DateTime n = now ?? DateTime.now();
  final Duration ago = n.difference(at);
  if (ago.inMinutes < 1) return 'Just now';
  if (ago.inHours < 1) return '${ago.inMinutes} min ago';
  final DateTime today = DateTime(n.year, n.month, n.day);
  final DateTime day = DateTime(at.year, at.month, at.day);
  final int days = today.difference(day).inDays;
  if (days == 0) return '${ago.inHours}h ago';
  if (days == 1) return 'Yesterday';
  if (days < 7) return '$days days ago';
  return '${at.day} ${_months[at.month - 1]}${at.year == n.year ? '' : ' ${at.year}'}';
}

/// "Pending" or "Answered" as a small pill.
class PrayerStatusBadge extends StatelessWidget {
  const PrayerStatusBadge(this.status, {super.key});

  final PrayerStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool answered = status == PrayerStatus.answered;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: 3),
      decoration: BoxDecoration(
        color: answered ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            answered ? Icons.check_circle : Icons.schedule,
            size: 13,
            color: answered ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: answered ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text that shows [maxLines] lines with "Read more" when it's longer.
class ExpandablePrayerText extends StatefulWidget {
  const ExpandablePrayerText(this.text, {this.maxLines = 6, this.fontSize, super.key});

  final String text;
  final int maxLines;

  /// Overrides the reading size (the compact wall cards use a smaller one).
  final double? fontSize;

  @override
  State<ExpandablePrayerText> createState() => _ExpandablePrayerTextState();
}

class _ExpandablePrayerTextState extends State<ExpandablePrayerText> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4, fontSize: widget.fontSize);
    return LayoutBuilder(
      builder: (context, constraints) {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final bool long = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _open ? null : widget.maxLines,
              overflow: _open ? null : TextOverflow.ellipsis,
            ),
            if (long)
              TextButton(
                onPressed: () => setState(() => _open = !_open),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 40),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                child: Text(_open ? 'Show less' : 'Read more'),
              ),
          ],
        );
      },
    );
  }
}
