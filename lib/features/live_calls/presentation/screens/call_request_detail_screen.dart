import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_button.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/premium_confirm_sheet.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/call_request.dart';
import '../providers/call_request_cancel_view_model.dart';
import '../providers/call_request_provider.dart';
import 'in_call_args.dart';

class CallRequestDetailScreen extends ConsumerWidget {
  const CallRequestDetailScreen({required this.requestId, super.key});

  final String requestId;

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final bool confirmed = await showPremiumConfirmSheet(
      context,
      title: 'Cancel this call?',
      message: 'This cancels your request. You can request a new call anytime.',
      confirmLabel: 'Cancel Call',
      isDestructive: true,
    );
    if (confirmed) {
      await ref.read(callRequestCancelViewModelProvider(requestId).notifier).cancel();
      if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRequest = ref.watch(callRequestProvider(requestId));

    return PremiumScaffold(
      title: 'Call Request',
      body: asyncRequest.when(
        data: (request) => _DetailBody(
          request: request,
          onCancel: () => _confirmCancel(context, ref),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(callRequestProvider(requestId)),
            child: const Text('Retry'),
          ),
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.request, required this.onCancel});

  final CallRequest request;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isCancelling = ref.watch(
      callRequestCancelViewModelProvider(request.id).select((s) => s.isLoading),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthCenter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('With', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    request.assignedAdminName ?? 'Any available admin',
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Reason', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(request.reason, style: textTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            if (request.canJoin)
              PremiumButton(
                label: 'Join Call',
                onPressed: () => context.push(
                  AppRoutes.liveCallInProgress,
                  extra: InCallArgs(callType: '1on1', callId: request.id),
                ),
              ),
            if (request.status == CallRequestStatus.pending ||
                (request.status == CallRequestStatus.approved &&
                    request.callStartedAt == null)) ...[
              const SizedBox(height: AppSpacing.md),
              PremiumButton(
                label: 'Cancel Call',
                variant: PremiumButtonVariant.tertiary,
                isLoading: isCancelling,
                onPressed: isCancelling ? null : onCancel,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
