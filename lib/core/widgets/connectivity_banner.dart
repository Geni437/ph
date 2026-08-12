import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity_provider.dart';
import '../theming/app_spacing.dart';

/// A slim offline banner shown above the current screen's content whenever
/// [isOnlineProvider] resolves to false. Composed once in `app.dart`'s
/// `MaterialApp.router(builder:)` so no individual screen needs to import
/// or know about connectivity.
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool> onlineAsync = ref.watch(isOnlineProvider);
    final bool offline = onlineAsync.hasValue && onlineAsync.value == false;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: offline ? _OfflineBar(ref: ref) : const SizedBox.shrink(),
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Container(
        width: double.infinity,
        color: scheme.error,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.wifi_off, size: 16, color: scheme.onError),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                "You're offline",
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: scheme.onError),
              ),
            ),
            GestureDetector(
              onTap: () => ref.invalidate(isOnlineProvider),
              child: Text(
                'Retry',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onError,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
