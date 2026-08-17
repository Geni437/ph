import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../../domain/entities/ministry_membership.dart';
import '../providers/ministry_members_provider.dart';
import '../widgets/ministry_member_tile.dart';

/// Leader-only in practice (see `ministryMembersProvider`) — "Requests"
/// and "Members" as two tabs of one screen, the same two-tabs-one-screen
/// shape `MySermonsScreen` used in Phase 3.
class MinistryMembersScreen extends StatefulWidget {
  const MinistryMembersScreen({required this.ministryId, super.key});

  final String ministryId;

  @override
  State<MinistryMembersScreen> createState() => _MinistryMembersScreenState();
}

class _MinistryMembersScreenState extends State<MinistryMembersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumScaffold(
      title: 'Manage Members',
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Requests'),
              Tab(text: 'Members'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _MembersByStatusTab(
                  ministryId: widget.ministryId,
                  status: MembershipStatus.pending,
                  emptyMessage: 'No pending requests.',
                ),
                _MembersByStatusTab(
                  ministryId: widget.ministryId,
                  status: MembershipStatus.approved,
                  emptyMessage: 'No members yet.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersByStatusTab extends ConsumerWidget {
  const _MembersByStatusTab({
    required this.ministryId,
    required this.status,
    required this.emptyMessage,
  });

  final String ministryId;
  final MembershipStatus status;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMembers = ref.watch(ministryMembersProvider(ministryId));
    return asyncMembers.when(
      data: (members) {
        final filtered = members
            .where((member) => member.status == status)
            .toList();
        if (filtered.isEmpty) return _EmptyState(message: emptyMessage);
        return MaxWidthCenter(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: filtered.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => MinistryMemberTile(
              ministryId: ministryId,
              member: filtered[index],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _EmptyState(
        message: "Couldn't load this list.",
        onRetry: () => ref.invalidate(ministryMembersProvider(ministryId)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
        ),
      ),
    );
  }
}
