import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity_provider.dart';
import '../theming/app_spacing.dart';

/// A slim offline banner shown above the current screen's content whenever
/// [isOnlineProvider] resolves to false. Composed once in `app.dart`'s
/// `MaterialApp.router(builder:)` so no individual screen needs to import
/// or know about connectivity.
class ConnectivityBanner extends ConsumerWidget {
  const ConnectivityBanner({required this.child, super.key});

  /// The app below the banner. While the banner shows it covers the status
  /// bar, so the app underneath stops reserving room for it.
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<bool> onlineAsync = ref.watch(isOnlineProvider);
    final bool offline = onlineAsync.hasValue && onlineAsync.value == false;

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: offline ? _OfflineBar(ref: ref) : const SizedBox.shrink(),
        ),
        // Always the same wrapper (only its flag changes), so the app's
        // state survives the banner coming and going.
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: offline, child: child),
        ),
      ],
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    // Red right up behind the status bar, not a black strip above it.
    return ColoredBox(
      color: scheme.error,
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.xs,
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
              TextButton(
                onPressed: () => ref.invalidate(isOnlineProvider),
                style: TextButton.styleFrom(foregroundColor: scheme.onError, minimumSize: const Size(48, 40)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
