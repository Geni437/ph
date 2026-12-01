import 'dart:async';
import 'dart:math' as math;

import 'package:chewie/chewie.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../config/env.dart';
import '../network/lan_media_source.dart';
import '../theming/app_colors.dart';

/// Plays an HLS (`.m3u8`) stream: the live service, the 24/7 TV channel
/// ([isLive] true) and hosted programmes (VOD ladders, [isLive] false).
/// Chewie owns fullscreen here (orientation lock + system UI handled
/// internally).
///
/// Built to survive a weak or bursty connection rather than give up:
///  * Live joins a safe distance behind the live edge ([_liveDelay]) instead
///    of ExoPlayer's default ~3 segments, so short dips in delivery are
///    absorbed by the window instead of the player running dry. ExoPlayer
///    keeps that offset as its target afterwards.
///  * Nothing plays until a forward buffer has built up ([_prerollLive] /
///    [_prerollVod]); ExoPlayer keeps downloading while paused, so a
///    viewer starts with seconds of video already on the phone.
///  * A stall never leaves the player paused. Only an explicit pause (the
///    viewer's tap, or the app going to the background) counts as paused;
///    anything else is resumed by a watchdog, and an error, a stuck
///    rebuffer or a live stream that "ended" reopens the stream and rejoins
///    behind the live edge, with backoff.
class HlsVideoPlayer extends StatefulWidget {
  const HlsVideoPlayer({
    required this.streamUrl,
    this.isLive = false,
    super.key,
  });

  final String streamUrl;

  /// A live playlist (service or 24/7 channel) rather than a programme.
  final bool isLive;

  @override
  State<HlsVideoPlayer> createState() => _HlsVideoPlayerState();
}

/// How far behind the live edge to join (capped by the playlist window).
const Duration _liveDelay = Duration(seconds: 16);

/// Always keep at least this much of the playlist window behind the join
/// point, so the segments the player is fetching aren't about to roll off.
const double _minWindowBehindFraction = 0.35;

/// Forward buffer required before playback starts.
const Duration _prerollLive = Duration(seconds: 6);
const Duration _prerollVod = Duration(seconds: 3);

/// Start anyway after this long, with whatever is buffered.
const Duration _prerollTimeout = Duration(seconds: 20);

/// A live rebuffer this long is treated as stuck: reopen and rejoin.
const Duration _stuckBufferingLive = Duration(seconds: 30);

class _HlsVideoPlayerState extends State<HlsVideoPlayer> {
  _TrackedVideoController? _video;
  ChewieController? _chewie;
  Timer? _watchdog;

  /// True while (re)opening the stream: shows the spinner, not the player.
  bool _connecting = true;

  /// Set once a reopen has been needed, so the spinner says why.
  bool _reconnecting = false;

  /// Gave up only for a programme that can't be loaded at all.
  bool _failed = false;

  int _attempt = 0;
  int _generation = 0;
  DateTime? _bufferingSince;

  /// The current open is playing from the LAN relay, not the public URL.
  bool _onLan = false;
  bool _stallProbeRunning = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
    _watchdog = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _generation++;
    _teardown();
    super.dispose();
  }

  void _teardown() {
    final video = _video;
    _chewie?.dispose();
    _chewie = null;
    _video = null;
    if (video != null) {
      video.removeListener(_onValue);
      unawaited(video.dispose());
    }
  }

  Future<void> _open() async {
    final int generation = ++_generation;
    // LAN-first: use the LAN relay when it's known to answer; otherwise
    // start on the public URL straight away and probe the LAN alongside,
    // switching over only if it answers. Off-network, nothing waits on it.
    final String? lan = _lanUrl;
    final bool? lanKnown = lan == null ? null : LanMediaSource.cachedProbe(lan);
    _onLan = lanKnown ?? false;
    final String url = _onLan ? lan! : _publicUrl;
    if (lan != null && lanKnown == null) {
      unawaited(
        LanMediaSource.probe(lan).then((ok) {
          if (ok && _isCurrent(generation) && !_onLan) _switchToLan();
        }),
      );
    }
    _log('open ${_onLan ? 'LAN' : 'public'}');
    final video = _TrackedVideoController(Uri.parse(url));
    _video = video;
    video.addListener(_onValue);
    try {
      await video.initialize();
      if (!_isCurrent(generation)) return;
      await video.setLooping(false);
      if (widget.isLive) await _joinBehindLive(video);
      await _preroll(video, generation);
      if (!_isCurrent(generation)) return;
      _attempt = 0;
      _bufferingSince = null;
      setState(() {
        _connecting = false;
        _reconnecting = false;
        _chewie = ChewieController(
          videoPlayerController: video,
          // autoPlay/looping stay off (defaults): playback is started below
          // only after the preroll, and a live playlist must never loop.
          isLive: widget.isLive,
          deviceOrientationsOnEnterFullScreen: const [
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ],
          // Back to whatever the phone allows, not locked to portrait.
          deviceOrientationsAfterFullScreen: DeviceOrientation.values,
        );
      });
      await video.play();
    } on Object catch (error) {
      _log('open failed: $error');
      if (!_isCurrent(generation)) return;
      _scheduleReopen();
    }
  }

  String get _publicUrl =>
      kDebugMode && Env.debugHlsUrlOverride.isNotEmpty ? Env.debugHlsUrlOverride : widget.streamUrl;

  String? get _lanUrl => LanMediaSource.lanCandidate(_publicUrl);

  /// Drop the public connection and reopen from the LAN (already probed OK).
  void _switchToLan() {
    _log('LAN reachable, switching');
    ++_generation;
    _teardown();
    setState(() => _connecting = true);
    unawaited(_open());
  }

  bool _isCurrent(int generation) => mounted && generation == _generation;

  /// For a live playlist the reported duration is the playlist window, and
  /// position 0 is its oldest segment.
  Future<void> _joinBehindLive(VideoPlayerController video) async {
    final Duration window = video.value.duration;
    // Not every platform reports the window (AVPlayer may give 0 or an
    // indefinite value); then keep the player's own default join point.
    if (window <= Duration.zero || window > const Duration(minutes: 10)) return;
    final int maxBehindMs = (window.inMilliseconds * (1 - _minWindowBehindFraction)).round();
    final int behindMs = math.min(_liveDelay.inMilliseconds, maxBehindMs);
    final Duration target = window - Duration(milliseconds: behindMs);
    _log('join: window=${window.inSeconds}s, ${behindMs ~/ 1000}s behind live');
    await video.seekTo(target);
  }

  /// Waits (paused; ExoPlayer keeps loading) for a forward buffer.
  Future<void> _preroll(VideoPlayerController video, int generation) async {
    final Duration need = widget.isLive ? _prerollLive : _prerollVod;
    final Stopwatch waited = Stopwatch()..start();
    while (_isCurrent(generation) && waited.elapsed < _prerollTimeout) {
      if (video.value.hasError) throw StateError(video.value.errorDescription ?? 'error');
      if (_bufferedAhead(video.value) >= need) break;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    _log(
      'preroll: ${_bufferedAhead(video.value).inMilliseconds}ms ahead '
      'after ${waited.elapsedMilliseconds}ms',
    );
  }

  static Duration _bufferedAhead(VideoPlayerValue value) {
    Duration ahead = Duration.zero;
    for (final range in value.buffered) {
      if (range.start <= value.position + const Duration(milliseconds: 500) && range.end > value.position) {
        final Duration d = range.end - value.position;
        if (d > ahead) ahead = d;
      }
    }
    return ahead;
  }

  void _scheduleReopen() {
    if (!mounted) return;
    if (!widget.isLive && _attempt >= 3) {
      _teardown();
      setState(() => _failed = true);
      return;
    }
    final int delaySeconds = math.min(15, 2 << math.min(_attempt, 3));
    _attempt++;
    final int generation = ++_generation;
    _teardown();
    setState(() {
      _connecting = true;
      _reconnecting = true;
    });
    _log('reopen in ${delaySeconds}s (attempt $_attempt)');
    Timer(Duration(seconds: delaySeconds), () {
      if (_isCurrent(generation)) unawaited(_open());
    });
  }

  void _tick() {
    final video = _video;
    if (video == null || _connecting || !mounted) return;
    final VideoPlayerValue value = video.value;
    if (value.hasError) {
      _log('error: ${value.errorDescription}');
      // Left the church network mid-stream: forget the LAN so the reopen
      // goes public instead of retrying an unreachable host.
      final String? lan = _lanUrl;
      if (_onLan && lan != null) LanMediaSource.markFailed(lan);
      _scheduleReopen();
      return;
    }
    if (value.isCompleted) {
      // A live playlist only "ends" when the publisher dropped or the
      // stream restarted; rejoin rather than sit on a finished player.
      if (widget.isLive) _scheduleReopen();
      return;
    }
    if (value.isBuffering) {
      _bufferingSince ??= DateTime.now();
      _probeLanOnStall();
      if (widget.isLive && DateTime.now().difference(_bufferingSince!) > _stuckBufferingLive) {
        _log('stuck buffering, rejoining');
        _scheduleReopen();
      }
      return;
    }
    _bufferingSince = null;
    // Not playing, not buffering, and nobody asked for a pause: resume.
    if (!value.isPlaying && !video.pauseRequested) {
      _log('resuming after unrequested pause');
      unawaited(video.play());
    }
  }

  /// Stalling on the public path: if the LAN relay answers now (the phone
  /// joined the church Wi-Fi), move over to it.
  void _probeLanOnStall() {
    final String? lan = _lanUrl;
    if (_onLan || lan == null || _stallProbeRunning) return;
    _stallProbeRunning = true;
    final int generation = _generation;
    unawaited(
      LanMediaSource.probe(lan).then((ok) {
        _stallProbeRunning = false;
        if (ok && _isCurrent(generation) && !_onLan) _switchToLan();
      }),
    );
  }

  // Debug-only playback event log (pause/resume/buffering transitions).
  bool _lastPlaying = false;
  bool _lastBuffering = false;
  void _onValue() {
    if (!kDebugMode) return;
    final value = _video?.value;
    if (value == null) return;
    if (value.isPlaying != _lastPlaying || value.isBuffering != _lastBuffering) {
      _lastPlaying = value.isPlaying;
      _lastBuffering = value.isBuffering;
      _log(
        'playing=${value.isPlaying} buffering=${value.isBuffering} '
        'pos=${value.position.inMilliseconds} '
        'ahead=${_bufferedAhead(value).inMilliseconds}',
      );
    }
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('HLSDBG $message');
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    if (_failed) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: AppColors.studioGround,
          child: Center(
            child: Text("Couldn't load this video.", style: text.bodySmall?.copyWith(color: AppColors.studioInk)),
          ),
        ),
      );
    }

    final chewie = _chewie;
    final video = _video;
    if (_connecting || chewie == null || video == null) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        // Video areas stay dark while loading, like the picture they hold.
        child: ColoredBox(
          color: AppColors.studioGround,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: AppColors.studioInk),
                if (_reconnecting) ...[
                  const SizedBox(height: 12),
                  Text('Reconnecting…', style: text.bodySmall?.copyWith(color: AppColors.studioInk)),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: video.value.aspectRatio == 0 ? 16 / 9 : video.value.aspectRatio,
      child: Chewie(controller: chewie),
    );
  }
}

/// Remembers whether a pause was actually asked for. Every deliberate pause
/// (chewie's button, the app going to the background, the plugin's own
/// end-of-video handling) goes through [pause]; a player that stops on its
/// own (a stall reported as `isPlaying: false`) does not.
class _TrackedVideoController extends VideoPlayerController {
  _TrackedVideoController(super.url) : super.networkUrl();

  bool pauseRequested = false;

  @override
  Future<void> pause() {
    pauseRequested = true;
    return super.pause();
  }

  @override
  Future<void> play() {
    pauseRequested = false;
    return super.play();
  }
}
