import 'package:flutter/material.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_scaffold.dart';
import '../widgets/navigation_cards_grid.dart';

/// The More tab — every section that doesn't have its own bottom-nav
/// slot, reached one tap away instead of competing for a scarce tab.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PremiumScaffold(
      title: 'More',
      large: true,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: MaxWidthCenter(child: NavigationCardsGrid()),
      ),
    );
  }
}
