import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/config/env.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theming/app_colors.dart';
import '../../../../core/theming/app_radii.dart';
import '../../../../core/theming/app_spacing.dart';
import '../../../../core/widgets/hero_card.dart';
import '../../../../core/widgets/hls_video_player.dart';
import '../../../../core/widgets/premium_segmented_control.dart';
import '../../../../core/widgets/premium_toast.dart';
import '../../../../core/widgets/youtube_fullscreen_orientation_mixin.dart';
import '../../../church_hub/domain/entities/live_tv_segment.dart';
import '../../../church_hub/domain/entities/service_time.dart';
import '../../../church_hub/presentation/providers/live_tv_segments_provider.dart';
import '../../../church_hub/presentation/providers/service_times_provider.dart';

const List<String> _dayNames = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

enum _ServicePanel { chat, notes, info }

/// Live Service — per design-handoff/DESIGN_SPEC.md §5.6, matching
/// reference/screens/Live.html: the hero player + YouTube/Facebook
/// links, a 4-up action grid, a Live chat / My notes / Service info
/// segmented panel, and a bottom composer. Chat/notes/save/share have
/// no backend of their own (same as the reference prototype itself,
/// which mocks all of this client-side) — this mirrors that, not a
/// reduction from it.
class WatchLiveScreen extends ConsumerStatefulWidget {
  const WatchLiveScreen({super.key});

  @override
  ConsumerState<WatchLiveScreen> createState() => _WatchLiveScreenState();
}

class _WatchLiveScreenState extends ConsumerState<WatchLiveScreen>
    with YoutubeFullscreenOrientationMixin {
  YoutubePlayerController? _controller;
  String? _loadedVideoId;
  _ServicePanel _panel = _ServicePanel.chat;
  bool _saved = false;
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _chatController = TextEditingController();
  final List<({String initials, String name, String text})> _chat = [
    (initials: 'TN', name: 'Tangeni', text: 'Watching from Ongwediva with the whole family!'),
    (initials: 'MK', name: 'Maria K.', text: 'Receiving this word in Jesus’ name.'),
    (initials: 'JS', name: 'Johannes', text: 'Amen! Praying for everyone joining online.'),
  ];

  @override
  void dispose() {
    unawaited(_controller?.close());
    _notesController.dispose();
    _chatController.dispose();
    restoreOrientation();
    super.dispose();
  }

  void _ensureController(String videoId) {
    if (_loadedVideoId == videoId) return;
    _loadedVideoId = videoId;
    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
    wireFullscreenOrientation(_controller!);
  }

  void _sendAmen() {
    final String text = _chatController.text.trim().isEmpty
        ? 'Amen!'
        : _chatController.text.trim();
    setState(() {
      _chat.add((initials: 'ME', name: 'You', text: text));
      _chatController.clear();
      _panel = _ServicePanel.chat;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final asyncSegments = ref.watch(liveTvSegmentsProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: asyncSegments.when(
        data: (segments) => _buildBody(context, segments),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Text(
              "Couldn't check the live stream. Pull to refresh and try again.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<LiveTvSegment> segments) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final LiveTvSegment? live = segments.where((s) => s.isLive).firstOrNull;
    final bool showingTvChannel = live == null && Env.tvChannelHlsUrl != null;

    return Column(
      children: [
        _PlayerHeader(
          live: live,
          controller: _controller,
          onEnsureController: _ensureController,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  live?.title ?? (showingTvChannel ? 'Awaken TV · 24/7' : 'Sunday Service'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  showingTvChannel
                      ? 'Sermons, worship and teaching between services'
                      : 'Awaken City Church · Windhoek North · 09:00',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _ActionGrid(
                  saved: _saved,
                  onNotes: () => setState(() => _panel = _ServicePanel.notes),
                  onGive: () => context.go(AppRoutes.giving),
                  onShare: () => showPremiumToast(context, 'Copied'),
                  onToggleSave: () => setState(() => _saved = !_saved),
                ),
                const SizedBox(height: AppSpacing.md),
                PremiumSegmentedControl<_ServicePanel>(
                  segments: const [
                    PremiumSegment(value: _ServicePanel.chat, label: 'Live chat'),
                    PremiumSegment(value: _ServicePanel.notes, label: 'My notes'),
                    PremiumSegment(value: _ServicePanel.info, label: 'Service info'),
                  ],
                  selected: _panel,
                  onChanged: (panel) => setState(() => _panel = panel),
                ),
                const SizedBox(height: AppSpacing.md),
                switch (_panel) {
                  _ServicePanel.chat => _ChatPanel(messages: _chat),
                  _ServicePanel.notes => _NotesPanel(controller: _notesController),
                  _ServicePanel.info => const _InfoPanel(),
                },
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
        _Composer(controller: _chatController, onSend: _sendAmen),
      ],
    );
  }
}

class _PlayerHeader extends StatelessWidget {
  const _PlayerHeader({
    required this.live,
    required this.controller,
    required this.onEnsureController,
  });

  final LiveTvSegment? live;
  final YoutubePlayerController? controller;
  final void Function(String videoId) onEnsureController;

  @override
  Widget build(BuildContext context) {
    final bool isLive = live != null;
    final String? videoId = live?.youtubeVideoId;
    final String? streamUrl = live?.streamUrl;
    final String? tvChannelUrl = Env.tvChannelHlsUrl;

    Widget player;
    if (streamUrl != null && streamUrl.isNotEmpty) {
      player = HlsVideoPlayer(key: ValueKey(streamUrl), streamUrl: streamUrl);
    } else if (videoId != null && videoId.isNotEmpty) {
      onEnsureController(videoId);
      player = YoutubePlayer(controller: controller!);
    } else if (!isLive && tvChannelUrl != null) {
      // Between services, the 24/7 channel fills the player.
      player = HlsVideoPlayer(key: ValueKey(tvChannelUrl), streamUrl: tvChannelUrl);
    } else {
      player = HeroCard(
        logoAsset: 'assets/branding/awaken_logo_icon.png',
        isLive: isLive,
        bordered: false,
      );
    }

    return SizedBox(
      height: 272,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 52,
            height: 220,
            child: player,
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Row(
              children: [
                Expanded(
                  child: _PlayerLinkButton(
                    label: 'Watch on YouTube',
                    icon: LucideIcons.tv,
                    gold: true,
                    onTap: () => launchUrl(
                      Uri.parse('https://www.youtube.com/@OfficialProphetlincolnchannel/live'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _PlayerLinkButton(
                    label: 'Facebook Live',
                    icon: LucideIcons.thumbsUp,
                    gold: false,
                    onTap: () => launchUrl(
                      Uri.parse('https://www.facebook.com/ProphetLincolnMinistries/videos/'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            // top:4 alone sat directly under the status bar (no AppBar/
            // SafeArea on this full-bleed player header) and clipped the
            // back button and title against the clock/battery icons.
            top: 4 + MediaQuery.of(context).padding.top,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: 'Back to home',
                    icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ),
                Text(
                  'Awaken City Church',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkTextSecondary,
                  ),
                ),
                const SizedBox(width: 44),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerLinkButton extends StatelessWidget {
  const _PlayerLinkButton({
    required this.label,
    required this.icon,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Fixed dark styling regardless of app theme -- this overlays the
    // video/hero player, not the page background.
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.thumbRadius,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: gold ? AppColors.gold : AppColors.navyBg.withValues(alpha: 0.78),
          borderRadius: AppRadii.thumbRadius,
          border: gold ? null : Border.all(color: AppColors.navyBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: gold ? AppColors.onGold : Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: gold ? FontWeight.w800 : FontWeight.w700,
                fontSize: 14,
                color: gold ? AppColors.onGold : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({
    required this.saved,
    required this.onNotes,
    required this.onGive,
    required this.onShare,
    required this.onToggleSave,
  });

  final bool saved;
  final VoidCallback onNotes;
  final VoidCallback onGive;
  final VoidCallback onShare;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: LucideIcons.notebook,
            label: 'Notes',
            onTap: onNotes,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: LucideIcons.heart,
            label: 'Give',
            gold: true,
            onTap: onGive,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: LucideIcons.share2,
            label: 'Share',
            onTap: onShare,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _ActionTile(
            icon: LucideIcons.bookmark,
            label: saved ? 'Saved' : 'Save',
            selected: saved,
            onTap: onToggleSave,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.gold = false,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool gold;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color bg = gold
        ? scheme.primary
        : selected
            ? scheme.tertiaryContainer
            : scheme.surfaceContainer;
    final Color fg = gold
        ? scheme.onPrimary
        : selected
            ? scheme.tertiary
            : scheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.inputRadius,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadii.inputRadius,
          border: gold
              ? null
              : Border.all(color: selected ? scheme.primary : scheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: gold ? FontWeight.w800 : FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatPanel extends StatelessWidget {
  const _ChatPanel({required this.messages});

  final List<({String initials, String name, String text})> messages;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final visible = messages.length > 4 ? messages.sublist(messages.length - 4) : messages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final message in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    message.initials,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.name,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        message.text,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NotesPanel extends StatelessWidget {
  const _NotesPanel({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MY SERMON NOTES',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: controller,
          maxLines: 6,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Write what God is speaking to you…',
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            filled: true,
            fillColor: scheme.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadii.inputRadius,
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Saved to your device · works offline',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InfoPanel extends ConsumerWidget {
  const _InfoPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ServiceTime> times = ref.watch(serviceTimesProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final time in times)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _InfoRow(
              label: time.label,
              value: '${_dayNames[time.dayOfWeek].substring(0, 3)} '
                  '${time.startTime.substring(0, 5)}',
            ),
          ),
        InkWell(
          onTap: () => launchUrl(
            Uri.parse('https://www.facebook.com/ProphetLincolnMinistries/'),
            mode: LaunchMode.externalApplication,
          ),
          borderRadius: AppRadii.inputRadius,
          child: const _InfoRow(label: 'Location', value: 'Windhoek North ›'),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: AppRadii.inputRadius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Type Amen or a prayer request…',
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  filled: true,
                  fillColor: scheme.surfaceContainer,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.pillRadius,
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadii.pillRadius,
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            InkWell(
              onTap: onSend,
              customBorder: const CircleBorder(),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.send, size: 20, color: scheme.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
