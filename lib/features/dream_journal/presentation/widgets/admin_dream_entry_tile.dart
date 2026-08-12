import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../domain/entities/admin_dream_entry.dart';
import '../providers/interpretation_reply_view_model.dart';

/// A review-queue row: requester name, the dream itself, and a reply
/// field — mirrors `AdminPrayerRequestTile`'s shape minus the status
/// selector, since dreams have no status concept.
class AdminDreamEntryTile extends ConsumerStatefulWidget {
  const AdminDreamEntryTile({required this.entry, super.key});

  final AdminDreamEntry entry;

  @override
  ConsumerState<AdminDreamEntryTile> createState() =>
      _AdminDreamEntryTileState();
}

class _AdminDreamEntryTileState extends ConsumerState<AdminDreamEntryTile> {
  late final TextEditingController _replyController = TextEditingController(
    text: widget.entry.interpretationReply ?? '',
  );

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AdminDreamEntry entry = widget.entry;
    final bool isReplying = ref.watch(
      interpretationReplyViewModelProvider(
        entry.id,
      ).select((state) => state.isLoading),
    );
    final notifier = ref.read(
      interpretationReplyViewModelProvider(entry.id).notifier,
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(entry.requesterName, style: textTheme.titleSmall),
              ),
              Text(
                formatShortDate(entry.dreamDate),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entry.title?.isNotEmpty == true) ...[
            Text(entry.title!, style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(entry.description, style: textTheme.bodyMedium),
          if (entry.mood != null || entry.tagName != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (entry.mood != null) Chip(label: Text(entry.mood!.label)),
                if (entry.tagName != null) Chip(label: Text(entry.tagName!)),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          PremiumTextField(
            label: 'Reply',
            hint: 'Share your thoughts on this dream...',
            controller: _replyController,
            maxLines: 3,
            enabled: !isReplying,
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: PremiumButton(
              label: 'Send Reply',
              variant: PremiumButtonVariant.secondary,
              isLoading: isReplying,
              onPressed: isReplying
                  ? null
                  : () {
                      final String reply = _replyController.text.trim();
                      if (reply.isEmpty) return;
                      unawaited(notifier.submitReply(reply));
                    },
            ),
          ),
        ],
      ),
    );
  }
}
