import 'dart:async';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// Plays a direct HLS (`.m3u8`) stream — used for `LiveStreamStatus`'s
/// `streamUrl` field, i.e. a real 24/7 TV network rather than a single
/// YouTube video. Chewie owns fullscreen here (orientation lock + system
/// UI handled internally), unlike `youtube_player_iframe` which needed
/// `YoutubeFullscreenOrientationMixin` to get the same behavior.
class HlsVideoPlayer extends StatefulWidget {
  const HlsVideoPlayer({required this.streamUrl, super.key});

  final String streamUrl;

  @override
  State<HlsVideoPlayer> createState() => _HlsVideoPlayerState();
}

class _HlsVideoPlayerState extends State<HlsVideoPlayer> {
  late final VideoPlayerController _videoController;
  ChewieController? _chewieController;
  Object? _initError;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.streamUrl),
    );
    unawaited(
      _videoController
          .initialize()
          .then((_) {
            if (!mounted) return;
            setState(() {
              _chewieController = ChewieController(
                videoPlayerController: _videoController,
                autoPlay: true,
                looping: true,
                deviceOrientationsOnEnterFullScreen: const [
                  DeviceOrientation.landscapeLeft,
                  DeviceOrientation.landscapeRight,
                ],
                deviceOrientationsAfterFullScreen: const [
                  DeviceOrientation.portraitUp,
                ],
              );
            });
          })
          .catchError((Object error) {
            if (!mounted) return;
            setState(() => _initError = error);
          }),
    );
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    unawaited(_videoController.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: Text(
              "Couldn't load the live stream.",
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      );
    }

    final chewie = _chewieController;
    if (chewie == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: _videoController.value.aspectRatio == 0
          ? 16 / 9
          : _videoController.value.aspectRatio,
      child: Chewie(controller: chewie),
    );
  }
}
