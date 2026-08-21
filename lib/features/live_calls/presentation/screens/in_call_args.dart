/// Everything `InCallScreen` needs to mint an Agora token and join,
/// passed via go_router `extra` — same "no second fetch" reasoning
/// `LessonStepArgs` uses. [callType] matches what the `mint-agora-token`
/// Edge Function expects verbatim ('1on1' or 'group'). [isHost] is only
/// meaningful for a group call — the caller already has the `GroupCall`
/// in memory (`createdBy == currentUserId`), so this avoids a second
/// fetch just to decide whether to show the host's "End Session" control.
class InCallArgs {
  const InCallArgs({
    required this.callType,
    required this.callId,
    this.isHost = false,
  });

  final String callType;
  final String callId;
  final bool isHost;
}
