import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/config/env.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/lan_media_source.dart';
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
import '../../data/repositories/live_service_repository_impl.dart';
import '../../domain/entities/live_chat_message.dart';
import '../providers/live_service_providers.dart';

const List<String> _dayNames = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

enum _ServicePanel { chat, notes, info }

/// Live Service — per design-handoff/DESIGN_SPEC.md §5.6, matching
/// reference/screens/Live.html: the hero player (in-app only; the old
/// "Watch on YouTube"/"Facebook Live" buttons are gone on purpose, so
/// viewers stay in the app), a 4-up action grid, a Live chat / My notes / Service info
/// segmented panel, and a bottom composer. The chat and notes belong to the
/// live broadcast (`live_tv_segments` row): chat is shared through Supabase
/// Realtime and kept with the archived service; notes are the member's own
/// and saved as they type (`service_notes`).
class WatchLiveScreen extends ConsumerStatefulWidget {
  const WatchLiveScreen({super.key});

  @override
  ConsumerState<WatchLiveScreen> createState() => _WatchLiveScreenState();
}

class _WatchLiveScreenState extends ConsumerState<WatchLiveScreen> with YoutubeFullscreenOrientationMixin {
  YoutubePlayerController? _controller;
  String? _loadedVideoId;
  _ServicePanel _panel = _ServicePanel.chat;
  bool _saved = false;
  final TextEditingController _chatController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    unawaited(_controller?.close());
    _reprobe?.cancel();
    _chatController.dispose();
    restoreOrientation();
    super.dispose();
  }

  /// Stream URLs whose playlist the relay says doesn't exist (404). A segment can
  /// stay marked live after the Studio closes mid-stream without "Stop live"; then
  /// the 24/7 channel should fill the player rather than a dead stream.
  final Set<String> _offAirStreams = {};
  String? _probedStream;
  Timer? _reprobe;

  void _checkStreamOnAir(String url) {
    if (_probedStream == url) return;
    _probedStream = url;
    _reprobe?.cancel();
    unawaited(_probe(url));
  }

  Future<void> _probe(String url) async {
    // A slow or failed probe proves nothing either way: keep the last answer.
    bool offAir = _offAirStreams.contains(url);
    // Ask the LAN relay first (fast in the building), then the public address.
    final String? lan = LanMediaSource.lanCandidate(url);
    for (final (String target, Duration timeout) in [
      if (lan != null) (lan, const Duration(milliseconds: 1500)),
      (url, const Duration(seconds: 8)),
    ]) {
      try {
        final Response<void> response = await Dio(
          BaseOptions(
            connectTimeout: timeout,
            receiveTimeout: timeout,
            validateStatus: (_) => true,
          ),
        ).head<void>(target);
        final int? status = response.statusCode;
        if (status == 404 || status == 200) {
          offAir = status == 404;
          break;
        }
      } on Object {
        // Timeout or no network: try the next address, else keep the last answer.
      }
    }
    if (!mounted || _probedStream != url) return;
    setState(() => offAir ? _offAirStreams.add(url) : _offAirStreams.remove(url));
    // Keep checking, so a stream that starts (or stops) is picked up.
    _reprobe = Timer(const Duration(seconds: 20), () {
      _probedStream = null;
      if (mounted) _checkStreamOnAir(url);
    });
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

  /// Posts to the live service's chat. An empty box sends "Amen!".
  Future<void> _send(LiveTvSegment? live) async {
    if (_sending) return;
    if (live == null) {
      showPremiumToast(context, 'Chat opens when a service is live');
      return;
    }
    if (ref.read(signedInUserIdProvider) == null) {
      showPremiumToast(context, 'Sign in to join the chat');
      unawaited(context.push(AppRoutes.login));
      return;
    }
    final String text = _chatController.text.trim().isEmpty ? 'Amen!' : _chatController.text.trim();
    setState(() {
      _sending = true;
      _panel = _ServicePanel.chat;
    });
    final result = await ref.read(liveServiceRepositoryProvider).sendChatMessage(segmentId: live.id, body: text);
    if (!mounted) return;
    setState(() => _sending = false);
    result.fold(
      (failure) => showPremiumToast(context, "Couldn't send. Check your connection and try again."),
      (_) => _chatController.clear(),
    );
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
    LiveTvSegment? live = segments.where((s) => s.isLive).firstOrNull;
    final String? liveUrl = live?.streamUrl;
    if (liveUrl != null && liveUrl.isNotEmpty) {
      _checkStreamOnAir(liveUrl);
      if (_offAirStreams.contains(liveUrl)) live = null;
    }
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
                  _ServicePanel.chat => _ChatPanel(live: live),
                  _ServicePanel.notes =>
                    live == null ? const _PanelNote('Notes open when a service is live.') : _NotesPanel(live: live),
                  _ServicePanel.info => const _InfoPanel(),
                },
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
        _Composer(
          controller: _chatController,
          enabled: live != null && !_sending,
          hint: live == null ? 'Chat opens when a service is live' : 'Say where you’re watching from…',
          onSend: () => _send(live),
        ),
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
      player = HlsVideoPlayer(key: ValueKey(streamUrl), streamUrl: streamUrl, isLive: true);
    } else if (videoId != null && videoId.isNotEmpty) {
      onEnsureController(videoId);
      player = YoutubePlayer(controller: controller!);
    } else if (!isLive && tvChannelUrl != null) {
      // Between services, the 24/7 channel fills the player.
      player = HlsVideoPlayer(
        key: ValueKey(tvChannelUrl),
        streamUrl: tvChannelUrl,
        isLive: true,
      );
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
          border: gold ? null : Border.all(color: selected ? scheme.primary : scheme.outlineVariant),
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

/// A one-line explanation in place of a panel that has nothing to show.
class _PanelNote extends StatelessWidget {
  const _PanelNote(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// The live service's chat: the latest messages, newest at the bottom.
class _ChatPanel extends ConsumerWidget {
  const _ChatPanel({required this.live});

  final LiveTvSegment? live;

  static const int _shown = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LiveTvSegment? segment = live;
    if (segment == null) {
      return const _PanelNote('Chat opens when a service is live. Say hello and where you’re watching from.');
    }
    final String? me = ref.watch(signedInUserIdProvider);
    return ref
        .watch(liveChatProvider(segment.id))
        .when(
          data: (messages) {
            if (messages.isEmpty) {
              return const _PanelNote('No messages yet. Be the first to say where you’re watching from.');
            }
            final List<LiveChatMessage> visible = messages.length > _shown
                ? messages.sublist(messages.length - _shown)
                : messages;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final message in visible) _ChatBubble(message: message, mine: message.userId == me)],
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => const _PanelNote("Couldn't load the chat. Check your connection."),
        );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.mine});

  final LiveChatMessage message;
  final bool mine;

  String get _initials {
    final List<String> parts = message.authorName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final String first = parts.first.substring(0, 1);
    final String last = parts.length > 1 ? parts.last.substring(0, 1) : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TimeOfDay time = TimeOfDay.fromDateTime(message.createdAt.toLocal());
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: mine ? scheme.secondary : scheme.primary, shape: BoxShape.circle),
            child: Text(
              _initials,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: mine ? scheme.onSecondary : scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: mine ? 'You' : message.authorName),
                      TextSpan(
                        text: '  ${time.format(context)}',
                        style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                Text(
                  message.body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The member's own notes for this service, saved to their account as they
/// type so they can come back to them later (My Sermons → Notes).
class _NotesPanel extends ConsumerStatefulWidget {
  const _NotesPanel({required this.live});

  final LiveTvSegment live;

  @override
  ConsumerState<_NotesPanel> createState() => _NotesPanelState();
}

enum _SaveState { idle, saving, saved, failed }

class _NotesPanelState extends ConsumerState<_NotesPanel> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  bool _loaded = false;
  String _lastSaved = '';
  _SaveState _saveState = _SaveState.idle;

  @override
  void dispose() {
    // Save anything typed in the last moment before leaving the screen.
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      unawaited(_save());
    }
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1200), () => unawaited(_save()));
  }

  Future<void> _save() async {
    final String? userId = ref.read(signedInUserIdProvider);
    final String text = _controller.text;
    if (userId == null || text == _lastSaved) return;
    if (mounted) setState(() => _saveState = _SaveState.saving);
    final result = await ref
        .read(liveServiceRepositoryProvider)
        .saveNoteForSegment(
          userId: userId,
          segmentId: widget.live.id,
          title: widget.live.title?.trim().isNotEmpty == true ? widget.live.title!.trim() : 'Live service',
          serviceDate: widget.live.startedAt,
          noteText: text,
        );
    result.fold((_) {}, (_) => _lastSaved = text);
    if (mounted) setState(() => _saveState = result.isSuccess ? _SaveState.saved : _SaveState.failed);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool signedIn = ref.watch(signedInUserIdProvider) != null;
    if (!signedIn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _PanelNote('Sign in to take notes. They’re saved to your account so you can come back to them.'),
          TextButton(onPressed: () => context.push(AppRoutes.login), child: const Text('Sign in')),
        ],
      );
    }
    final asyncNote = ref.watch(serviceNoteForSegmentProvider(widget.live.id));
    if (!_loaded && asyncNote.hasValue) {
      _loaded = true;
      _lastSaved = asyncNote.value?.noteText ?? '';
      _controller.text = _lastSaved;
    }
    final String status = switch (_saveState) {
      _SaveState.saving => 'Saving…',
      _SaveState.saved => 'Saved to your account',
      _SaveState.failed => "Couldn't save. We'll try again when you keep typing.",
      _SaveState.idle => 'Saved to your account as you type',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MY SERMON NOTES', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: scheme.primary)),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _controller,
          enabled: _loaded || asyncNote.hasError,
          onChanged: _onChanged,
          maxLines: 6,
          style: Theme.of(context).textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: _loaded || asyncNote.hasError ? 'Write what God is speaking to you…' : 'Loading your notes…',
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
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
          status,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: _saveState == _SaveState.failed ? scheme.error : scheme.onSurfaceVariant,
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
              value:
                  '${_dayNames[time.dayOfWeek].substring(0, 3)} '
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
  const _Composer({required this.controller, required this.enabled, required this.hint, required this.onSend});

  final TextEditingController controller;
  final bool enabled;
  final String hint;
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
                enabled: enabled,
                maxLength: 500,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: hint,
                  counterText: '',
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
              onTap: enabled ? onSend : null,
              customBorder: const CircleBorder(),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: enabled ? scheme.primary : scheme.outlineVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.send, size: 20, color: scheme.onPrimary, semanticLabel: 'Send'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
