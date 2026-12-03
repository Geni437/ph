import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'radio_desk_protocol.dart';

/// What the radio desk engine tells the admin app (PROTOCOL §4).
sealed class DeskEvent {
  const DeskEvent();
}

class DeskConnected extends DeskEvent {
  const DeskConnected();
}

class DeskDisconnected extends DeskEvent {
  const DeskDisconnected();
}

class DeskStateEvent extends DeskEvent {
  const DeskStateEvent(this.snapshot);
  final DeskSnapshot snapshot;
}

class DeskMetersEvent extends DeskEvent {
  const DeskMetersEvent(this.meters);
  final DeskMeters meters;
}

/// The publish address was refused or the connection dropped: the engine
/// needs a fresh signed URL.
class DeskNeedPublishUrl extends DeskEvent {
  const DeskNeedPublishUrl();
}

/// A command's outcome: its ack, and the reply some commands send first
/// (`inputs`, `outputs`, `stripAdded`).
class DeskReply {
  const DeskReply({required this.ok, this.error, this.data});

  final bool ok;
  final String? error;
  final Map<String, dynamic>? data;
}

class _Pending {
  _Pending(this.completer);
  final Completer<DeskReply> completer;
  Map<String, dynamic>? data;
}

/// The control socket to `kingdom_mixer --mode radio`. Keeps reconnecting
/// (with backoff) until [close], since the engine may still be starting.
class RadioDeskClient {
  RadioDeskClient(
    this.uri, {
    this.maxBackoff = const Duration(seconds: 5),
    this.replyTimeout = const Duration(seconds: 20),
  });

  final Uri uri;
  final Duration maxBackoff;

  /// Device scans can take a few seconds.
  final Duration replyTimeout;

  final StreamController<DeskEvent> _events = StreamController.broadcast();
  final Map<String, _Pending> _pending = {};
  WebSocketChannel? _channel;
  bool _closed = false;
  bool _connected = false;
  int _nextId = 1;

  Stream<DeskEvent> get events => _events.stream;
  bool get isConnected => _connected;

  /// Starts the connect/reconnect loop; returns immediately.
  void start() => unawaited(_connectLoop());

  Future<void> _connectLoop() async {
    var attempt = 0;
    while (!_closed) {
      try {
        final channel = WebSocketChannel.connect(uri);
        await channel.ready;
        if (_closed) {
          await channel.sink.close();
          return;
        }
        _channel = channel;
        _connected = true;
        attempt = 0;
        _events.add(const DeskConnected());
        await channel.stream.forEach(_handle);
      } on Object {
        // Engine not listening yet, or the connection dropped: retry below.
      }
      if (_connected) {
        _connected = false;
        _channel = null;
        _failPending('The sound desk disconnected');
        if (!_closed) _events.add(const DeskDisconnected());
      }
      if (_closed) return;
      attempt++;
      final int ms = min(maxBackoff.inMilliseconds, 250 * (1 << min(attempt, 5)));
      await Future<void>.delayed(Duration(milliseconds: ms));
    }
  }

  void _handle(Object? message) {
    if (message is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(message);
    } on FormatException {
      return;
    }
    if (decoded is! Map) return;
    final Map<String, dynamic> json = decoded.cast<String, dynamic>();
    final String? id = json['id'] == null ? null : '${json['id']}';
    switch (json['type']) {
      case 'state':
        _events.add(DeskStateEvent(DeskSnapshot.fromJson(json)));
      case 'meters':
        _events.add(DeskMetersEvent(DeskMeters.fromJson(json)));
      case 'needPublishUrl':
        _events.add(const DeskNeedPublishUrl());
      case 'ack':
        final _Pending? pending = _pending.remove(id);
        pending?.completer.complete(
          DeskReply(ok: (json['ok'] as bool?) ?? false, error: json['error'] as String?, data: pending.data),
        );
      default:
        // A command's reply (sent before its ack); unknown types are ignored
        // so either side can be newer (PROTOCOL §0).
        if (id != null) _pending[id]?.data = json;
    }
  }

  /// Sends a command and waits for its ack. Not connected: fails at once
  /// (commands aren't queued: a stale one replayed later would be worse).
  Future<DeskReply> request(Map<String, dynamic> command) {
    final channel = _channel;
    if (channel == null || !_connected) {
      return Future.value(const DeskReply(ok: false, error: "The sound desk isn't running"));
    }
    final String id = '${_nextId++}';
    final pending = _Pending(Completer<DeskReply>());
    _pending[id] = pending;
    channel.sink.add(jsonEncode({...command, 'id': id}));
    return pending.completer.future.timeout(
      replyTimeout,
      onTimeout: () {
        _pending.remove(id);
        return const DeskReply(ok: false, error: "The sound desk didn't answer");
      },
    );
  }

  void _failPending(String why) {
    for (final _Pending p in _pending.values) {
      if (!p.completer.isCompleted) p.completer.complete(DeskReply(ok: false, error: why));
    }
    _pending.clear();
  }

  Future<void> close() async {
    _closed = true;
    _connected = false;
    _failPending('The sound desk closed');
    await _channel?.sink.close();
    await _events.close();
  }
}
