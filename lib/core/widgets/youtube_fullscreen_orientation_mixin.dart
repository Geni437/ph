import 'dart:async';

import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// `youtube_player_iframe` v6's built-in fullscreen (via `OverlayPortal`)
/// only expands the *widget* to cover the screen — it does not rotate the
/// device to landscape or hide the status/nav bars, so on a real phone the
/// video still plays letterboxed in portrait. This mixin hooks the
/// controller's fullscreen listener to actually lock landscape and go
/// edge-to-edge while fullscreen is active, and restores both on exit.
///
/// Usage: call [wireFullscreenOrientation] once after creating a
/// [YoutubePlayerController], and [restoreOrientation] from `dispose()`.
mixin YoutubeFullscreenOrientationMixin {
  void wireFullscreenOrientation(YoutubePlayerController controller) {
    controller.setFullScreenListener(_onFullScreenChanged);
  }

  void _onFullScreenChanged(bool isFullscreen) {
    if (isFullscreen) {
      unawaited(
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]),
      );
      unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky));
    } else {
      restoreOrientation();
    }
  }

  /// Hands orientation back to the system (an empty list), so the phone's
  /// own rotation setting applies again; locking to portrait here left the
  /// whole app unable to rotate after one visit to a video.
  void restoreOrientation() {
    unawaited(SystemChrome.setPreferredOrientations(const []));
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }
}
