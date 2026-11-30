import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env.dart';

/// LAN-first playback. While the media server sits behind a slow uplink, a
/// phone on the church's own network can fetch HLS from the box directly
/// (milliseconds) instead of out through the uplink and back via Cloudflare
/// (tens of seconds per segment).
///
/// When a LAN base is configured for a public base (`MEDIA_LIVE_LAN_BASE_URL`
/// for the relay's live/TV HLS, `MEDIA_SERVER_LAN_BASE_URL` for programme
/// HLS from the API), [lanCandidate] maps a public URL onto it and [probe]
/// checks reachability with a short GET. Callers start the public URL first
/// and switch only if the probe succeeds, so an off-network phone (mobile
/// data) never waits on the LAN.
abstract final class LanMediaSource {
  static const Duration _timeout = Duration(seconds: 1);

  /// Reuse a probe result this long, so reopening after a stall doesn't
  /// re-probe every time (and an off-network phone doesn't keep trying).
  static const Duration _okTtl = Duration(minutes: 5);
  static const Duration _failTtl = Duration(seconds: 20);

  static final Map<String, ({bool ok, DateTime at})> _cache = {};
  static final Map<String, Future<bool>> _inFlight = {};

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      sendTimeout: _timeout,
      responseType: ResponseType.plain,
      // Any status is an answer; only 200 counts as reachable.
      validateStatus: (_) => true,
    ),
  );

  static List<(String public, String lan)> get _bases => [
        (Env.mediaLiveBaseUrl, Env.mediaLiveLanBaseUrl),
        (Env.mediaServerBaseUrl, Env.mediaServerLanBaseUrl),
      ];

  /// The LAN equivalent of [publicUrl], or null when there isn't one.
  static String? lanCandidate(String publicUrl) {
    for (final (String public, String lan) in _bases) {
      if (public.isEmpty || lan.isEmpty) continue;
      final String prefix = public.endsWith('/') ? public : '$public/';
      if (publicUrl.startsWith(prefix)) {
        final String base = lan.endsWith('/') ? lan.substring(0, lan.length - 1) : lan;
        return '$base/${publicUrl.substring(prefix.length)}';
      }
    }
    return null;
  }

  /// Cached result for [lanUrl]'s host, if still fresh.
  static bool? cachedProbe(String lanUrl) {
    final entry = _cache[lanUrl];
    if (entry == null) return null;
    final Duration ttl = entry.ok ? _okTtl : _failTtl;
    return DateTime.now().difference(entry.at) < ttl ? entry.ok : null;
  }

  /// Record that [lanUrl] stopped working (e.g. the phone left the Wi-Fi).
  static void markFailed(String lanUrl) {
    _cache[lanUrl] = (ok: false, at: DateTime.now());
  }

  /// True when [lanUrl] answers 200 within about a second.
  static Future<bool> probe(String lanUrl, {bool force = false}) {
    if (!force) {
      final bool? cached = cachedProbe(lanUrl);
      if (cached != null) return Future.value(cached);
    }
    return _inFlight[lanUrl] ??= _probe(lanUrl).whenComplete(() => _inFlight.remove(lanUrl));
  }

  static Future<bool> _probe(String lanUrl) async {
    bool ok;
    try {
      final response = await _dio.get<String>(lanUrl).timeout(_timeout * 2);
      ok = response.statusCode == 200;
    } on Object {
      ok = false;
    }
    _cache[lanUrl] = (ok: ok, at: DateTime.now());
    if (kDebugMode) debugPrint('HLSDBG lan probe ${ok ? 'OK' : 'failed'}');
    return ok;
  }
}
