import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_spacing.dart';
import 'dashboard_tile.dart';

/// "Watch Live", "Give", and "Events" are wired to their real
/// destinations now that `live_church`/`giving`/`events` exist; Pray
/// (Phase 7) stays inert until its phase ships.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  static const List<(IconData, String, String?)> _actions = [
    (Icons.volunteer_activism_outlined, 'Give', AppRoutes.giving),
    (Icons.live_tv_outlined, 'Watch Live', AppRoutes.live),
    (Icons.event_outlined, 'Events', AppRoutes.events),
    (Icons.favorite_border, 'Pray', null),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _actions.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: DashboardTile(
              icon: _actions[i].$1,
              label: _actions[i].$2,
              compact: true,
              onTap: _actions[i].$3 == null
                  ? null
                  : () => context.push(_actions[i].$3!),
            ),
          ),
        ],
      ],
    );
  }
}
