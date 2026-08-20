import 'package:freezed_annotation/freezed_annotation.dart';

part 'agora_join_token.freezed.dart';

/// A short-lived Agora RTC join token minted by the `mint-agora-token`
/// Edge Function. The App Certificate used to sign it never reaches the
/// client — only this token and the channel name do.
@freezed
sealed class AgoraJoinToken with _$AgoraJoinToken {
  const factory AgoraJoinToken({
    required String token,
    required String channelName,
  }) = _AgoraJoinToken;
}
