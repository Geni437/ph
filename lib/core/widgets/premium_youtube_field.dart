import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../theming/app_radii.dart';
import '../theming/app_spacing.dart';
import 'premium_text_field.dart';

/// A text field for a YouTube URL or bare video ID — either is accepted
/// and normalized to a bare ID via [YoutubePlayerController.convertUrlToId]
/// before being written to [controller], matching the raw-ID shape
/// `sermons.video_url`/`live_stream_status.youtube_video_id` already store
/// (see their migration comments). Shows a live preview player beneath the
/// field once a valid ID is present, so the admin can confirm the right
/// video before publishing.
class PremiumYoutubeField extends StatefulWidget {
  const PremiumYoutubeField({
    required this.label,
    required this.controller,
    super.key,
  });

  final String label;
  final TextEditingController controller;

  @override
  State<PremiumYoutubeField> createState() => _PremiumYoutubeFieldState();
}

class _PremiumYoutubeFieldState extends State<PremiumYoutubeField> {
  YoutubePlayerController? _previewController;
  String? _previewedVideoId;

  @override
  void dispose() {
    unawaited(_previewController?.close());
    super.dispose();
  }

  void _handleChanged(String raw) {
    final String trimmed = raw.trim();
    final String? videoId = trimmed.isEmpty
        ? null
        : YoutubePlayerController.convertUrlToId(trimmed) ??
              (trimmed.length == 11 ? trimmed : null);

    // Normalize a pasted full URL down to a bare ID, matching what's
    // already stored in the database — but only once it resolves cleanly,
    // so a still-being-typed value isn't stomped on every keystroke.
    if (videoId != null && videoId != trimmed) {
      widget.controller.value = TextEditingValue(
        text: videoId,
        selection: TextSelection.collapsed(offset: videoId.length),
      );
    }

    if (videoId == _previewedVideoId) return;
    setState(() {
      _previewedVideoId = videoId;
      unawaited(_previewController?.close());
      _previewController = videoId == null
          ? null
          : YoutubePlayerController.fromVideoId(videoId: videoId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PremiumTextField(
          label: widget.label,
          controller: widget.controller,
          onChanged: _handleChanged,
          hint: 'https://youtube.com/watch?v=... or a video ID',
          prefixIcon: Icons.play_circle_outline,
        ),
        if (_previewController != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadii.mdRadius,
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: YoutubePlayer(controller: _previewController!),
            ),
          ),
        ],
      ],
    );
  }
}
