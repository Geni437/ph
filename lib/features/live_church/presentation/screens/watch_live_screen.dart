import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  bool _immersive = false;

  /// One player for both orientations: the key keeps it (and the stream it
  /// is playing) alive when rotating moves it to a different place in the
  /// layout, instead of tearing it down and reconnecting.
  final GlobalKey _playerKey = GlobalKey(debugLabel: 'live-player');

  /// Sideways is full-screen video: the system bars hide until the phone
  /// turns back (or the screen closes).
  void _setImmersive(bool on) {
    if (on == _immersive) return;
    _immersive = on;
    unawaited(SystemChrome.setEnabledSystemUIMode(on ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge));
  }

  @override
  void dispose() {
    if (_immersive) unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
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
      // The app shell around this screen already makes room for the
      // keyboard; resizing here too took the space off twice (overflow).
      resizeToAvoidBottomInset: false,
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

    // Turned sideways, the screen is the video: there's no room for the
    // panels under a fixed-height player, so the player fills it instead.
    _setImmersive(MediaQuery.orientationOf(context) == Orientation.landscape);
    if (MediaQuery.orientationOf(context) == Orientation.landscape) {
      return _PlayerHeader(
        key: _playerKey,
        live: live,
        controller: _controller,
        onEnsureController: _ensureController,
        fill: true,
      );
    }

    // Portrait: measured from the space this screen actually gets (which
    // shrinks while the keyboard is open), never from fixed sizes. The picture
    // is 16:9 of the width under the title row, the controls sit in one row,
    // and the chosen panel fills whatever is left.
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final bool showComposer = _panel == _ServicePanel.chat && live != null;
    final String title = live?.title ?? (showingTvChannel ? 'Awaken TV · 24/7' : 'Sunday Service');
    final String subtitle = showingTvChannel
        ? 'Sermons, worship and teaching between services'
        : 'Awaken City Church · Windhoek North';

    return LayoutBuilder(
      builder: (context, constraints) {
        final double ideal = constraints.maxWidth * 9 / 16 + _PlayerHeader.titleHeight;
        // Keep room for the controls, a few lines of the panel and the composer.
        final double keep = (keyboardOpen ? 0 : 56) + 56 + (showComposer ? 64 : 0) + 96;
        final double headerHeight = (constraints.maxHeight - keep).clamp(0.0, ideal);
        return Column(
          children: [
            _PlayerHeader(
              key: _playerKey,
              live: live,
              controller: _controller,
              onEnsureController: _ensureController,
              height: headerHeight,
            ),
            if (!keyboardOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                child: _TitleBlock(title: title, subtitle: subtitle, live: live != null),
              ),
            _ControlRow(
              panel: _panel,
              onPanel: (panel) => setState(() => _panel = panel),
              saved: _saved,
              onGive: () => context.go(AppRoutes.giving),
              onShare: () => showPremiumToast(context, 'Copied'),
              onToggleSave: () => setState(() => _saved = !_saved),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: switch (_panel) {
                _ServicePanel.chat => _ChatPanel(live: live),
                _ServicePanel.notes =>
                  live == null ? const _PanelNote('Notes open when a service is live.') : _NotesPanel(live: live),
                _ServicePanel.info => const _InfoPanel(),
              },
            ),
            if (showComposer)
              _Composer(
                controller: _chatController,
                enabled: !_sending,
                hint: 'Message',
                onSend: () => _send(live),
              ),
          ],
        );
      },
    );
  }
}

class _PlayerHeader extends StatelessWidget {
  const _PlayerHeader({
    super.key,
    required this.live,
    required this.controller,
    required this.onEnsureController,
    this.fill = false,
    this.height = 272,
  });

  /// The back button and church name above the picture.
  static const double titleHeight = 52;

  /// Total height in portrait (title row + picture); ignored when [fill].
  final double height;

  /// Fill the available height (landscape) instead of the fixed header.
  final bool fill;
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

    // One dark band for the header and the picture, like a video app.
    return Container(
      height: fill ? null : height,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(color: AppColors.studioGround),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: titleHeight,
            bottom: 0,
            child: Center(child: player),
          ),
          Positioned(
            left: 8,
            right: 8,
            top: 4 + MediaQuery.paddingOf(context).top,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: 'Back to home',
                    icon: const Icon(LucideIcons.chevronLeft, color: AppColors.studioInk),
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                ),
                Text(
                  'Awaken City Church',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.studioInk,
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

/// The service name and where it's from, kept to two short lines.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.subtitle, required this.live});

  final String title;
  final String subtitle;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: [
        if (live) ...[
          DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.onAirLight, borderRadius: AppRadii.pillRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              child: Text(
                'LIVE',
                style: text.labelSmall?.copyWith(color: AppColors.darkText, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.titleMedium),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One row: the panel tabs (Chat · Notes · Info) on the left, then Give,
/// Share and Save. It scrolls sideways on narrow screens rather than
/// squeezing anything.
class _ControlRow extends StatelessWidget {
  const _ControlRow({
    required this.panel,
    required this.onPanel,
    required this.saved,
    required this.onGive,
    required this.onShare,
    required this.onToggleSave,
  });

  final _ServicePanel panel;
  final ValueChanged<_ServicePanel> onPanel;
  final bool saved;
  final VoidCallback onGive;
  final VoidCallback onShare;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    Widget tab(_ServicePanel value, String label) {
      final bool on = panel == value;
      return Padding(
        padding: const EdgeInsets.only(right: AppSpacing.xs),
        child: ChoiceChip(
          selected: on,
          showCheckmark: false,
          onSelected: (_) => onPanel(value),
          label: Text(label),
          labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 13,
            color: on ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
          selectedColor: scheme.primaryContainer,
          backgroundColor: scheme.surfaceContainer,
          side: BorderSide.none,
          shape: const StadiumBorder(),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    Widget action(String tooltip, IconData icon, VoidCallback onTap, {bool on = false}) => IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      isSelected: on,
      icon: Icon(icon, size: 20, color: on ? scheme.primary : scheme.onSurface),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          tab(_ServicePanel.chat, 'Chat'),
          tab(_ServicePanel.notes, 'Notes'),
          tab(_ServicePanel.info, 'Info'),
          const SizedBox(width: AppSpacing.xs),
          action('Give', LucideIcons.heart, onGive),
          action('Share', LucideIcons.share2, onShare),
          action(
            saved ? 'Saved' : 'Save',
            saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmark,
            onToggleSave,
            on: saved,
          ),
        ],
      ),
    );
  }
}

/// A short message centred in a panel that has nothing to show yet.
class _PanelNote extends StatelessWidget {
  const _PanelNote(this.message, {this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 32, color: scheme.onSurfaceVariant),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// The live chat, laid out like a messaging app: newest at the bottom, the
/// member's own messages on the right in olive, everyone else's on the left
/// with their initial; consecutive messages from one person are grouped.
class _ChatPanel extends ConsumerWidget {
  const _ChatPanel({required this.live});

  final LiveTvSegment? live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LiveTvSegment? segment = live;
    if (segment == null) {
      return const _PanelNote(
        'Chat opens when a service is live. Say hello and where you’re watching from.',
        icon: LucideIcons.messageCircle,
      );
    }
    final String? me = ref.watch(signedInUserIdProvider);
    return ref
        .watch(liveChatProvider(segment.id))
        .when(
          data: (messages) {
            if (messages.isEmpty) {
              return const _PanelNote(
                'No messages yet. Be the first to say where you’re watching from.',
                icon: LucideIcons.messageCircle,
              );
            }
            bool sameSender(LiveChatMessage a, LiveChatMessage b) =>
                a.userId == b.userId && b.createdAt.difference(a.createdAt).inMinutes.abs() < 5;
            return ListView.builder(
              reverse: true,
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                // reverse: index 0 is the newest message.
                final int idx = messages.length - 1 - i;
                final LiveChatMessage m = messages[idx];
                final LiveChatMessage? before = idx > 0 ? messages[idx - 1] : null;
                final LiveChatMessage? after = idx < messages.length - 1 ? messages[idx + 1] : null;
                return _ChatBubble(
                  message: m,
                  mine: m.userId == me,
                  firstInGroup: before == null || !sameSender(before, m),
                  lastInGroup: after == null || !sameSender(m, after),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => const _PanelNote("Couldn't load the chat. Check your connection."),
        );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.mine,
    required this.firstInGroup,
    required this.lastInGroup,
  });

  final LiveChatMessage message;
  final bool mine;
  final bool firstInGroup;
  final bool lastInGroup;

  String get _initial {
    final String name = message.authorName.trim();
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final String time = TimeOfDay.fromDateTime(message.createdAt.toLocal()).format(context);
    final Color bg = mine ? scheme.primary : scheme.surfaceContainerHigh;
    final Color fg = mine ? scheme.onPrimary : scheme.onSurface;
    const Radius big = Radius.circular(18);
    const Radius tail = Radius.circular(4);
    final BorderRadius radius = BorderRadius.only(
      topLeft: big,
      topRight: big,
      bottomLeft: !mine && lastInGroup ? tail : big,
      bottomRight: mine && lastInGroup ? tail : big,
    );
    const double avatar = 28;

    final Widget bubble = Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs + 2),
      decoration: BoxDecoration(color: bg, borderRadius: radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!mine && firstInGroup)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                message.authorName,
                style: text.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              Text(message.body, style: text.bodyMedium?.copyWith(color: fg, height: 1.35)),
              Text(time, style: text.labelSmall?.copyWith(color: fg.withValues(alpha: 0.7), fontSize: 11)),
            ],
          ),
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.only(top: firstInGroup ? AppSpacing.sm : 2),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!mine) ...[
            if (lastInGroup)
              CircleAvatar(
                radius: avatar / 2,
                backgroundColor: scheme.primaryContainer,
                child: Text(_initial, style: text.labelMedium?.copyWith(color: scheme.onPrimaryContainer)),
              )
            else
              const SizedBox(width: avatar),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          // Bubbles take at most ~78% of the width, like messaging apps.
          Flexible(
            child: FractionallySizedBox(
              widthFactor: 1,
              alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
                child: Align(alignment: mine ? Alignment.centerRight : Alignment.centerLeft, child: bubble),
              ),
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
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Sign in to take notes. They’re saved to your account so you can come back to them.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              TextButton(onPressed: () => context.push(AppRoutes.login), child: const Text('Sign in')),
            ],
          ),
        ),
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
    // The note fills the panel and grows with it; nothing has a fixed height.
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: _loaded || asyncNote.hasError,
              onChanged: _onChanged,
              expands: true,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
              decoration: InputDecoration(
                hintText: _loaded || asyncNote.hasError ? 'Write what God is speaking to you…' : 'Loading your notes…',
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                filled: true,
                fillColor: scheme.surfaceContainer,
                border: const OutlineInputBorder(borderRadius: AppRadii.inputRadius, borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            status,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: _saveState == _SaveState.failed ? scheme.error : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPanel extends ConsumerWidget {
  const _InfoPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ServiceTime> times = ref.watch(serviceTimesProvider).value ?? const [];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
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

/// The message box, messaging-app style: a rounded field that grows to a
/// few lines, and a round send button.
class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.enabled, required this.hint, required this.onSend});

  final TextEditingController controller;
  final bool enabled;
  final String hint;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                maxLength: 500,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: hint,
                  counterText: '',
                  isDense: true,
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  filled: true,
                  fillColor: scheme.surfaceContainerHigh,
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  border: const OutlineInputBorder(borderRadius: AppRadii.xlRadius, borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton.filled(
              tooltip: 'Send',
              onPressed: enabled ? onSend : null,
              icon: const Icon(LucideIcons.sendHorizontal, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
