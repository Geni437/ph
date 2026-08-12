import 'package:flutter/material.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';

/// Shared chrome for the four auth screens — gradient background, glass
/// [PremiumAppBar] with an optional back button, and a centered glass
/// [PremiumCard] hosting the screen's form. Mirrors `SplashHeroSection`'s
/// exact composition so the auth screens read as part of the same visual
/// language rather than a bolted-on flow.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.child,
    this.showBackButton = false,
    super.key,
  });

  final String title;
  final Widget child;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PremiumAppBar(
        title: title,
        glass: true,
        leading: showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: dark
              ? AppColors.sanctuaryGradientDark
              : AppColors.sanctuaryGradient,
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/branding/awaken_lockup_white.png',
                    width: 180,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PremiumCard(
                    variant: PremiumCardVariant.glass,
                    child: child,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
