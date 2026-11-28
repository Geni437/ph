import 'package:flutter/material.dart';

import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/premium_app_bar.dart';
import '../../../../core/widgets/premium_card.dart';

/// Shared chrome for the four auth screens — gradient background, glass
/// [PremiumAppBar], and a centered glass [PremiumCard] hosting the
/// screen's form. Mirrors `SplashHeroSection`'s exact composition so
/// the auth screens read as part of the same visual language rather
/// than a bolted-on flow. The back button is automatic — [PremiumAppBar]
/// shows one whenever the route can actually pop (register/forgot
/// password, both pushed from login), never on login or the deep-link
/// reset screen, which have nowhere to go back to.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PremiumAppBar(title: title, glass: true),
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
                    'assets/branding/awaken_logo_icon.png',
                    width: 110,
                    height: 110,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'AWAKEN CITY CHURCH',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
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
