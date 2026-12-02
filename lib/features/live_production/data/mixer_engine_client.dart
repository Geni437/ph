import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'mixer_protocol.dart';

/// Everything the engine can tell the admin app (PROTOCOL §2, engine → admin).
sealed class MixerEvent {
  const MixerEvent();
}

class MixerConnected extends MixerEvent {
  const MixerConnected();
}

class MixerDisconnected extends MixerEvent {
  const MixerDisconnected();
}

class MixerStateEvent extends MixerEvent {
  const MixerStateEvent(this.state);
  final MixerState state;
}

class MixerFrameEvent extends MixerEvent {
  const MixerFrameEvent(this.frame);
  final MixerFrame frame;
}

class MixerPairedEvent extends MixerEvent {
  const MixerPairedEvent(this.pairing);
  final MixerPairing pairing;
}

class MixerLocalDevicesEvent extends MixerEvent {
  const MixerLocalDevicesEvent(this.devices);
  final LocalCaptureDevices devices;
}

class MixerNeedRtmpUrlEvent extends MixerEvent {
  const MixerNeedRtmpUrlEvent();
}

class MixerAckEvent extends MixerEvent {
  const MixerAckEvent({required this.id, required this.ok, this.error});
  final String id;
  final bool ok;
  final String? error;
}

/// The control socket to `kingdom_mixer`. Keeps reconnecting (with backoff)
/// until [close], since the engine may still be starting, or may restart.
class MixerEngineClient {
  MixerEngineClient(this.uri, {this.maxBackoff = const Duration(seconds: 5)});

  final Uri uri;
  final Duration maxBackoff;

  final StreamController<MixerEvent> _events = StreamController.broadcast();
  WebSocketChannel? _channel;
  bool _closed = false;
  bool _connected = false;
  int _nextId = 1;

  Stream<MixerEvent> get events => _events.stream;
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
        _events.add(const MixerConnected());
        await channel.stream.forEach(_handle);
      } on Object {
        // Engine not listening yet, or the connection dropped: retry below.
      }
      if (_connected) {
        _connected = false;
        _channel = null;
        if (!_closed) _events.add(const MixerDisconnected());
      }
      if (_closed) return;
      attempt++;
      final int ms = min(maxBackoff.inMilliseconds, 250 * (1 << min(attempt, 5)));
      await Future<void>.delayed(Duration(milliseconds: ms));
    }
  }

  void _handle(Object? message) {
    if (message is String) {
      final Object? decoded;
      try {
        decoded = jsonDecode(message);
      } on FormatException {
        return;
      }
      if (decoded is! Map) return;
      final json = decoded.cast<String, dynamic>();
      switch (json['type']) {
        case 'state':
          _events.add(MixerStateEvent(MixerState.fromJson(json)));
        case 'paired':
          _events.add(MixerPairedEvent(MixerPairing(
            name: (json['name'] as String?) ?? 'Camera',
            token: (json['token'] as String?) ?? '',
            url: (json['url'] as String?) ?? '',
          )));
        case 'localDevices':
          _events.add(MixerLocalDevicesEvent(LocalCaptureDevices.fromJson(json)));
        case 'needRtmpUrl':
          _events.add(const MixerNeedRtmpUrlEvent());
        case 'ack':
          _events.add(MixerAckEvent(
            id: '${json['id']}',
            ok: (json['ok'] as bool?) ?? false,
            error: json['error'] as String?,
          ));
        default:
          // Unknown types are ignored so either side can be newer (PROTOCOL §0).
          break;
      }
    } else if (message is List<int>) {
      final MixerFrame? frame = MixerFrame.decode(
        message is Uint8List ? message : Uint8List.fromList(message),
      );
      if (frame != null) _events.add(MixerFrameEvent(frame));
    }
  }

  /// Sends a command, tagging it with an `id` that the engine echoes in its `ack`.
  /// Returns false when not connected (the command is dropped, not queued:
  /// a stale cut replayed after a reconnect would be worse than none).
  bool send(Map<String, dynamic> command) {
    final channel = _channel;
    if (channel == null || !_connected) return false;
    channel.sink.add(jsonEncode({...command, 'id': '${_nextId++}'}));
    return true;
  }

  Future<void> close() async {
    _closed = true;
    _connected = false;
    await _channel?.sink.close();
    await _events.close();
  }
}
