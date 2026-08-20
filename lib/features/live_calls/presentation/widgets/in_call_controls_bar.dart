import 'package:flutter/material.dart';

import '../providers/call_session_state.dart';

/// Mic/camera/switch-camera/speaker/leave — shared by both 1-on-1 and
/// group calls, since the controller underneath doesn't know which
/// kind of call it's in.
class InCallControlsBar extends StatelessWidget {
  const InCallControlsBar({
    required this.state,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onSwitchCamera,
    required this.onToggleSpeaker,
    required this.onLeave,
    super.key,
  });

  final CallSessionState state;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onSwitchCamera;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ControlButton(
                icon: state.isMicMuted ? Icons.mic_off : Icons.mic,
                onPressed: onToggleMic,
              ),
              _ControlButton(
                icon: state.isCameraOff ? Icons.videocam_off : Icons.videocam,
                onPressed: onToggleCamera,
              ),
              _ControlButton(
                icon: Icons.cameraswitch,
                onPressed: onSwitchCamera,
              ),
              _ControlButton(
                icon: state.isSpeakerOn ? Icons.volume_up : Icons.hearing,
                onPressed: onToggleSpeaker,
              ),
              _ControlButton(
                icon: Icons.call_end,
                backgroundColor: Colors.red,
                onPressed: onLeave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 26,
      backgroundColor: backgroundColor ?? Colors.white24,
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }
}
