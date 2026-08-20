import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/config/env.dart';
import '../../../auth/presentation/providers/current_user_id_provider.dart';
import 'call_session_state.dart';

/// Drives one live Agora RTC session. Deliberately **not** a
/// `@riverpod`/`Future`+`Result` provider like the rest of this feature —
/// `agora_rtc_engine`'s `RtcEngineEventHandler` is callback-driven and the
/// engine is a long-lived object with its own lifecycle (create once,
/// join, leave, dispose), not a single async read/write. This is the one
/// deliberate deviation from this feature's usual convention.
///
/// Shared by both 1-on-1 and group calls — the channel/token/uid are all
/// it's given; it has no idea which kind of call it's in.
class CallSessionController extends Notifier<CallSessionState> {
  RtcEngine? _engine;

  @override
  CallSessionState build() {
    ref.onDispose(_disposeEngine);
    return const CallSessionState();
  }

  Future<void> join({required String channelName, required String token}) async {
    if (state.status == CallConnectionStatus.connecting ||
        state.status == CallConnectionStatus.joined) {
      return;
    }
    state = const CallSessionState(status: CallConnectionStatus.connecting);

    final micStatus = await Permission.microphone.request();
    final cameraStatus = await Permission.camera.request();
    if (!micStatus.isGranted || !cameraStatus.isGranted) {
      state = state.copyWith(
        status: CallConnectionStatus.failed,
        errorMessage: 'Camera and microphone permission are required to join a call.',
      );
      return;
    }

    if (!Env.isAgoraConfigured) {
      state = state.copyWith(
        status: CallConnectionStatus.failed,
        errorMessage: 'Live Calls is not configured.',
      );
      return;
    }

    try {
      final engine = createAgoraRtcEngine();
      _engine = engine;
      await engine.initialize(const RtcEngineContext(appId: Env.agoraAppId));
      await engine.enableVideo();
      await engine.enableAudio();
      await engine.setChannelProfile(ChannelProfileType.channelProfileCommunication);
      await engine.startPreview();

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            state = state.copyWith(status: CallConnectionStatus.joined);
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            state = state.copyWith(remoteUids: [...state.remoteUids, remoteUid]);
          },
          onUserOffline: (connection, remoteUid, reason) {
            state = state.copyWith(
              remoteUids: state.remoteUids.where((uid) => uid != remoteUid).toList(),
            );
          },
          onError: (err, msg) {
            state = state.copyWith(status: CallConnectionStatus.failed, errorMessage: msg);
          },
          onLeaveChannel: (connection, stats) {
            state = state.copyWith(status: CallConnectionStatus.ended, remoteUids: const []);
          },
        ),
      );

      await engine.joinChannelWithUserAccount(
        token: token,
        channelId: channelName,
        userAccount: ref.read(currentUserIdProvider),
        // Explicit publish/subscribe flags — leaving these unset is a
        // known Agora gotcha where a join can succeed (onJoinChannelSuccess
        // fires) but neither side ever sees the other, since the engine
        // doesn't reliably infer "publish my camera/mic and subscribe to
        // everyone else's" from clientRoleType/channelProfile alone.
        options: const ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          channelProfile: ChannelProfileType.channelProfileCommunication,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          autoSubscribeVideo: true,
          autoSubscribeAudio: true,
        ),
      );
    } on Object catch (e) {
      state = state.copyWith(status: CallConnectionStatus.failed, errorMessage: e.toString());
    }
  }

  Future<void> leave() async {
    await _engine?.leaveChannel();
    await _disposeEngine();
    state = const CallSessionState(status: CallConnectionStatus.ended);
  }

  Future<void> toggleMic() async {
    final muted = !state.isMicMuted;
    await _engine?.muteLocalAudioStream(muted);
    state = state.copyWith(isMicMuted: muted);
  }

  Future<void> toggleCamera() async {
    final off = !state.isCameraOff;
    await _engine?.muteLocalVideoStream(off);
    await _engine?.enableLocalVideo(!off);
    state = state.copyWith(isCameraOff: off);
  }

  Future<void> switchCamera() async {
    await _engine?.switchCamera();
    state = state.copyWith(isFrontCamera: !state.isFrontCamera);
  }

  Future<void> toggleSpeaker() async {
    final speakerOn = !state.isSpeakerOn;
    await _engine?.setEnableSpeakerphone(speakerOn);
    state = state.copyWith(isSpeakerOn: speakerOn);
  }

  RtcEngine? get engineOrNull => _engine;

  Future<void> _disposeEngine() async {
    final engine = _engine;
    _engine = null;
    if (engine == null) return;
    await engine.leaveChannel();
    await engine.release();
  }
}

final callSessionControllerProvider =
    NotifierProvider<CallSessionController, CallSessionState>(CallSessionController.new);
