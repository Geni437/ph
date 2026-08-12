import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/utils/date_formatting.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_text_field.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';
import '../../domain/entities/admin_prayer_request.dart';
import '../../domain/entities/prayer_request_status.dart';
import '../providers/prayer_request_decision_view_model.dart';

/// A review-queue row. The status selector and reply field only render
/// for an admin — a ministry leader viewing the same tile sees the
/// message/requester/ministry/status read-only, since their own
/// `setStatus`/`submitReply` calls would be rejected by RLS regardless.
/// This client-side check exists only to avoid showing controls that
/// would silently fail; RLS remains the actual enforcement.
class AdminPrayerRequestTile extends ConsumerStatefulWidget {
  const AdminPrayerRequestTile({required this.request, super.key});

  final AdminPrayerRequest request;

  @override
  ConsumerState<AdminPrayerRequestTile> createState() =>
      _AdminPrayerRequestTileState();
}

class _AdminPrayerRequestTileState
    extends ConsumerState<AdminPrayerRequestTile> {
  late final TextEditingController _replyController = TextEditingController(
    text: widget.request.adminReply ?? '',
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
    final AdminPrayerRequest request = widget.request;
    final bool isAdmin =
        ref.watch(currentProfileProvider).value?.role == UserRole.admin;
    final bool isDeciding = ref.watch(
      prayerRequestDecisionViewModelProvider(
        request.id,
      ).select((state) => state.isLoading),
    );
    final notifier = ref.read(
      prayerRequestDecisionViewModelProvider(request.id).notifier,
    );

    return PremiumCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                request.isAnonymous ? Icons.person_off_outlined : Icons.person_outline,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  request.isAnonymous
                      ? 'Anonymous'
                      : (request.requesterName ?? 'Member'),
                  style: textTheme.titleSmall,
                ),
              ),
              Text(
                formatShortDate(request.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(request.message, style: textTheme.bodyMedium),
          if (request.ministryName != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Chip(label: Text(request.ministryName!)),
          ],
          const SizedBox(height: AppSpacing.md),
          if (isAdmin)
            _AdminControls(
              request: request,
              replyController: _replyController,
              isDeciding: isDeciding,
              onSetStatus: notifier.setStatus,
              onSubmitReply: () {
                final String reply = _replyController.text.trim();
                if (reply.isEmpty) return;
                unawaited(notifier.submitReply(reply));
              },
            )
          else
            Text(
              'Status: ${_statusLabel(request.status)}',
              style: textTheme.labelMedium,
            ),
        ],
      ),
    );
  }
}

String _statusLabel(PrayerRequestStatus status) => switch (status) {
  PrayerRequestStatus.received => 'Received',
  PrayerRequestStatus.praying => 'Praying',
  PrayerRequestStatus.answered => 'Answered',
};

class _AdminControls extends StatelessWidget {
  const _AdminControls({
    required this.request,
    required this.replyController,
    required this.isDeciding,
    required this.onSetStatus,
    required this.onSubmitReply,
  });

  final AdminPrayerRequest request;
  final TextEditingController replyController;
  final bool isDeciding;
  final ValueChanged<PrayerRequestStatus> onSetStatus;
  final VoidCallback onSubmitReply;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: PrayerRequestStatus.values.map((status) {
            return ChoiceChip(
              label: Text(_statusLabel(status)),
              selected: request.status == status,
              onSelected: isDeciding ? null : (_) => onSetStatus(status),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        PremiumTextField(
          label: 'Reply',
          hint: 'Write a reply the requester will see...',
          controller: replyController,
          maxLines: 3,
          enabled: !isDeciding,
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: PremiumButton(
            label: 'Send Reply',
            variant: PremiumButtonVariant.secondary,
            isLoading: isDeciding,
            onPressed: isDeciding ? null : onSubmitReply,
          ),
        ),
      ],
    );
  }
}
