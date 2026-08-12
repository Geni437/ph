import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/premium_button.dart';
import '../../domain/entities/ministry_membership.dart';
import '../providers/membership_view_model.dart';
import '../providers/my_membership_provider.dart';

/// Reflects the signed-in member's own request/membership state for one
/// ministry: no row → "Request to Join"; `pending` → awaiting the
/// leader's decision; `approved` → "Leave"; `declined` → re-request.
/// Every interaction saves immediately, the same single-tap-action
/// pattern `RsvpButton` already uses.
class MembershipButton extends ConsumerWidget {
  const MembershipButton({required this.ministryId, super.key});

  final String ministryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MinistryMembership? membership = ref.watch(
      myMembershipProvider(ministryId),
    ).value;
    final bool isSaving = ref.watch(
      membershipViewModelProvider(ministryId).select((state) => state.isLoading),
    );
    final notifier = ref.read(membershipViewModelProvider(ministryId).notifier);

    final (String label, PremiumButtonVariant variant, VoidCallback? onPressed) =
        switch (membership?.status) {
          null => (
            'Request to Join',
            PremiumButtonVariant.primary,
            notifier.requestToJoin,
          ),
          MembershipStatus.pending => (
            'Request Sent',
            PremiumButtonVariant.secondary,
            null,
          ),
          MembershipStatus.approved => (
            'Leave',
            PremiumButtonVariant.tertiary,
            notifier.leave,
          ),
          MembershipStatus.declined => (
            'Declined — Request Again',
            PremiumButtonVariant.secondary,
            notifier.requestToJoin,
          ),
        };

    return PremiumButton(
      label: label,
      variant: variant,
      isLoading: isSaving,
      onPressed: isSaving ? null : onPressed,
    );
  }
}
