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

  void restoreOrientation() {
    unawaited(
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]),
    );
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  }
}
