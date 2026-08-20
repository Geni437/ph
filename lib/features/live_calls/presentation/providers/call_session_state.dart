import 'package:freezed_annotation/freezed_annotation.dart';

part 'call_session_state.freezed.dart';

enum CallConnectionStatus { idle, connecting, joined, ended, failed }

/// Observable state for one live Agora session — translated from the
/// engine's callback events by `CallSessionController`. Not a
/// `Result`/`AsyncValue`-driven read like the rest of this feature's
/// providers, since the engine itself is long-lived and callback-driven,
/// not a single Future.
@freezed
sealed class CallSessionState with _$CallSessionState {
  const factory CallSessionState({
    @Default(CallConnectionStatus.idle) CallConnectionStatus status,
    @Default(<int>[]) List<int> remoteUids,
    @Default(false) bool isMicMuted,
    @Default(false) bool isCameraOff,
    @Default(true) bool isFrontCamera,
    @Default(true) bool isSpeakerOn,
    String? errorMessage,
  }) = _CallSessionState;
}
