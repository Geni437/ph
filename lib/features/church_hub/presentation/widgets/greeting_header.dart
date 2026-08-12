import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theming/app_spacing.dart';
import '../../../profile/presentation/providers/current_profile_provider.dart';

String _greetingFor(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// Time-of-day-aware greeting + the signed-in member's name. Cosmetic —
/// falls back to just the greeting (no error UI) while the profile is
/// loading or if it fails to load, since a missing name here isn't worth
/// interrupting the dashboard over.
class GreetingHeader extends ConsumerWidget {
  const GreetingHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);
    final greeting = _greetingFor(DateTime.now().hour);
    final String? name = profileAsync.value?.displayName;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Text(
        name == null ? greeting : '$greeting, $name',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}
