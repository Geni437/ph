import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/max_width_center.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../widgets/prayer_wall_post_form.dart';

/// The compose screen — pops back to the feed on a successful submit,
/// where the new post appears at the top (the feed's own provider is
/// invalidated by `SubmitWallPostViewModel`), the same visible-
/// confirmation-by-seeing-it pattern a typical social feed uses.
class SubmitWallPostScreen extends StatelessWidget {
  const SubmitWallPostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PremiumAppBar(title: 'Post to Wall'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: MaxWidthCenter(
            child: PrayerWallPostForm(onSubmitted: () => context.pop()),
          ),
        ),
      ),
    );
  }
}
