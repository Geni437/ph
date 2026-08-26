import 'dart:async';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../data/repositories/agora_call_service_impl.dart';
import '../../data/repositories/live_calls_repository_impl.dart';
import '../providers/call_session_controller.dart';
import '../providers/call_session_state.dart';
import '../providers/group_call_end_view_model.dart';
import '../widgets/in_call_controls_bar.dart';
import 'in_call_args.dart';

const Duration _groupCallEndPollInterval = Duration(seconds: 10);

/// Shared by both 1-on-1 and group calls — parameterized by [args] only.
/// Mints a token, joins the Agora channel, and renders local/remote video.
class InCallScreen extends ConsumerStatefulWidget {
  const InCallScreen({required this.args, super.key});

  final InCallArgs args;

  @override
  ConsumerState<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends ConsumerState<InCallScreen> {
  String? _mintError;
  String? _channelName;
  bool _hasMarkedStarted = false;
  Timer? _endPollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _connect());
    if (widget.args.callType == 'group') {
      // No push infrastructure exists in this app, so a participant
      // finding out the host ended the session relies on polling this
      // row rather than Supabase Realtime (unused anywhere else in this
      // codebase) or a push notification.
      _endPollTimer = Timer.periodic(_groupCallEndPollInterval, (_) => _checkEnded());
    }
  }

  @override
  void dispose() {
    _endPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkEnded() async {
    final result = await ref.read(liveCallsRepositoryProvider).getGroupCall(widget.args.callId);
    if (!mounted) return;
    result.fold((failure) {}, (groupCall) {
      if (groupCall.callEndedAt != null) unawaited(_leave());
    });
  }

  Future<void> _connect() async {
    final agora = ref.read(agoraCallServiceProvider);
    final result = await agora.mintJoinToken(
      callType: widget.args.callType,
      callId: widget.args.callId,
    );
    if (!mounted) return;
    result.fold(
      (failure) => setState(() => _mintError = 'Could not join this call.'),
      (joinToken) async {
        setState(() => _channelName = joinToken.channelName);
        await ref
            .read(callSessionControllerProvider.notifier)
            .join(channelName: joinToken.channelName, token: joinToken.token);
      },
    );
  }

  Future<void> _leave() async {
    _endPollTimer?.cancel();
    await ref.read(callSessionControllerProvider.notifier).leave();
    if (widget.args.callType == '1on1') {
      await ref
          .read(liveCallsRepositoryProvider)
          .markCallEnded(widget.args.callId);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _endSessionForEveryone() async {
    await ref.read(groupCallEndViewModelProvider(widget.args.callId).notifier).end();
    await _leave();
  }

  @override
  Widget build(BuildContext context) {
    final CallSessionState sessionState = ref.watch(callSessionControllerProvider);

    ref.listen(callSessionControllerProvider, (previous, next) {
      if (next.status == CallConnectionStatus.joined && !_hasMarkedStarted) {
        _hasMarkedStarted = true;
        final repository = ref.read(liveCallsRepositoryProvider);
        unawaited(
          widget.args.callType == '1on1'
              ? repository.markCallStarted(widget.args.callId)
              : repository.markGroupCallStarted(widget.args.callId),
        );
      }
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: _mintError != null
              ? _ErrorBody(message: _mintError!, onBack: () => Navigator.of(context).pop())
              : sessionState.status == CallConnectionStatus.failed
              ? _ErrorBody(
                  message: sessionState.errorMessage ?? 'Could not join this call.',
                  onBack: () => Navigator.of(context).pop(),
                )
              : Stack(
                  children: [
                    _RemoteVideoArea(
                      remoteUids: sessionState.remoteUids,
                      channelName: _channelName,
                    ),
                    Positioned(
                      top: 16,
                      right: 16,
                      width: 110,
                      height: 150,
                      child: sessionState.isCameraOff
                          ? const ColoredBox(color: Colors.black54)
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _LocalVideoPreview(),
                            ),
                    ),
                    if (sessionState.status == CallConnectionStatus.connecting)
                      const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    if (widget.args.isHost && widget.args.callType == 'group')
                      Positioned(
                        top: AppSpacing.md,
                        left: AppSpacing.md,
                        child: SafeArea(
                          bottom: false,
                          child: TextButton.icon(
                            onPressed: _endSessionForEveryone,
                            icon: const Icon(Icons.stop_circle_outlined, color: Colors.white),
                            label: const Text(
                              'End Session',
                              style: TextStyle(color: Colors.white),
                            ),
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black45,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: InCallControlsBar(
                        state: sessionState,
                        onToggleMic: () =>
                            ref.read(callSessionControllerProvider.notifier).toggleMic(),
                        onToggleCamera: () =>
                            ref.read(callSessionControllerProvider.notifier).toggleCamera(),
                        onSwitchCamera: () =>
                            ref.read(callSessionControllerProvider.notifier).switchCamera(),
                        onToggleSpeaker: () =>
                            ref.read(callSessionControllerProvider.notifier).toggleSpeaker(),
                        onLeave: _leave,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _RemoteVideoArea extends ConsumerWidget {
  const _RemoteVideoArea({required this.remoteUids, required this.channelName});

  final List<int> remoteUids;
  final String? channelName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RtcEngine? engine =
        ref.read(callSessionControllerProvider.notifier).engineOrNull;
    final String? channel = channelName;
    if (engine == null || channel == null || remoteUids.isEmpty) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: Text('Waiting for the other participant…', style: TextStyle(color: Colors.white70)),
        ),
      );
    }
    final int remoteUid = remoteUids.first;
    return SizedBox.expand(
      child: AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: engine,
          canvas: VideoCanvas(uid: remoteUid),
          connection: RtcConnection(channelId: channel),
          // Default TextureView rendering shows a persistent black frame
          // for the camera feed on several real Android devices (a known
          // Agora/Flutter issue, notably on Samsung One UI) — SurfaceView
          // avoids it.
          useAndroidSurfaceView: true,
        ),
      ),
    );
  }
}

class _LocalVideoPreview extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RtcEngine? engine =
        ref.read(callSessionControllerProvider.notifier).engineOrNull;
    if (engine == null) return const ColoredBox(color: Colors.black54);
    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: engine,
        canvas: const VideoCanvas(uid: 0),
        useAndroidSurfaceView: true,
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 16),
          TextButton(onPressed: onBack, child: const Text('Go Back')),
        ],
      ),
    );
  }
}
