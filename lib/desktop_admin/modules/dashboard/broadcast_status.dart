import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env.dart';
import '../../../features/church_hub/domain/entities/live_tv_segment.dart';
import '../../../features/church_hub/presentation/providers/live_tv_segments_provider.dart';

/// What a status node may honestly claim. Never "up" without a confirmed
/// answer from the thing itself (PRODUCT.md: status you can trust).
enum Signal { up, down, off, unknown, checking }

final Dio _probe = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 6),
    receiveTimeout: const Duration(seconds: 6),
    validateStatus: (_) => true,
  ),
);

Future<Signal> _head(String url) async {
  try {
    final Response<void> r = await _probe.head<void>(url);
    final int code = r.statusCode ?? 0;
    if (code >= 200 && code < 400) return Signal.up;
    if (code == 404) return Signal.off;
    return Signal.down;
  } on Object {
    return Signal.unknown;
  }
}

/// The self-hosted media server's API (`/health` also checks its database).
final FutureProvider<Signal> serverHealthProvider = FutureProvider.autoDispose<Signal>((ref) async {
  if (!Env.isMediaServerConfigured) return Signal.unknown;
  try {
    final Response<void> r = await _probe.get<void>('${Env.mediaServerBaseUrl}/health');
    return r.statusCode == 200 ? Signal.up : Signal.down;
  } on Object {
    return Signal.down;
  }
});

/// The 24/7 channel is on air when its playlist exists on the relay.
final FutureProvider<Signal> tvChannelSignalProvider = FutureProvider.autoDispose<Signal>((ref) async {
  final String? url = Env.tvChannelHlsUrl;
  if (url == null) return Signal.unknown;
  return _head(url);
});

/// The live service as members see it: a segment marked live AND its
/// stream actually published. A segment left marked live after a Studio
/// crash reads as [LiveSignal.stale], not live.
class LiveSignal {
  const LiveSignal(this.signal, {this.segment, this.stale = false});

  final Signal signal;
  final LiveTvSegment? segment;
  final bool stale;
}

final FutureProvider<LiveSignal> liveSignalProvider = FutureProvider.autoDispose<LiveSignal>((ref) async {
  final List<LiveTvSegment> segments = await ref.watch(liveTvSegmentsProvider.future);
  final LiveTvSegment? live = segments.where((s) => s.isLive).firstOrNull;
  final String? url = live?.streamUrl;
  if (live == null) return const LiveSignal(Signal.off);
  if (url == null || url.isEmpty) return LiveSignal(Signal.up, segment: live); // External (YouTube) live.
  final Signal reachable = await _head(url);
  if (reachable == Signal.off) return LiveSignal(Signal.off, segment: live, stale: true);
  return LiveSignal(reachable, segment: live);
});
