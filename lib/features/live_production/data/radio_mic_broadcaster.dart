import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'mixer_engine_launcher.dart';

/// A sound input on this PC: a microphone, a USB audio interface, a mixing
/// desk's USB output.
class RadioInput {
  const RadioInput({required this.name, required this.id});

  final String name;

  /// The WASAPI device id GStreamer's `wasapi2src` takes.
  final String id;
}

class RadioPublishTarget {
  const RadioPublishTarget({required this.rtmpUrl, this.wsUrl});

  /// Signed RTMP address of media-relay's `live/radio` (reachable on the LAN).
  final String rtmpUrl;

  /// The same publish through the API's WebSocket ingest, from any network.
  final String? wsUrl;
}

/// Puts a presenter's microphone on the radio: GStreamer (the copy that ships
/// with the Studio engine) captures the input and encodes 128k AAC in FLV,
/// which goes to media-relay as stream key `radio`. server/radio then takes it
/// on air within seconds.
///
/// Over the WebSocket ingest when the server offers it (works from any
/// network, like the Studio), else straight to RTMP.
class RadioMicBroadcaster {
  RadioMicBroadcaster({required this.onEnded});

  /// Called once when the broadcast stops by itself (process exit, socket
  /// closed), with why; not after [stop].
  final void Function(String reason) onEnded;

  Process? _process;
  WebSocketChannel? _socket;
  StreamSubscription<List<int>>? _stdout;
  bool _stopping = false;
  int _bytes = 0;
  final List<String> _stderr = [];

  /// Bytes sent so far over the WebSocket (0 when publishing over RTMP).
  int get bytesSent => _bytes;

  bool get isRunning => _process != null;

  /// The PC's sound inputs, through `gst-device-monitor`. Loopback ("what the
  /// speakers play") is left out.
  static Future<List<RadioInput>> listInputs() async {
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) return const [];
    final ProcessResult result = await Process.run(
      '$bin\\gst-device-monitor-1.0.exe',
      ['Audio/Source'],
      environment: MixerEngineLauncher.gstreamerEnvironment(),
    );
    return parseDeviceMonitor(result.stdout as String);
  }

  /// Parses `gst-device-monitor-1.0 Audio/Source` output. Visible for tests.
  static List<RadioInput> parseDeviceMonitor(String output) {
    final List<RadioInput> inputs = [];
    for (final String block in output.split('Device found:').skip(1)) {
      final String? name = RegExp(r'^\s*name\s*:\s*(.+)$', multiLine: true).firstMatch(block)?.group(1)?.trim();
      final String? id = RegExp(r'^\s*device\.id\s*=\s*(.+)$', multiLine: true).firstMatch(block)?.group(1)?.trim();
      final bool loopback = RegExp(r'wasapi2\.device\.loopback\s*=\s*true').hasMatch(block);
      if (name == null || id == null || loopback || name.startsWith('Default Audio Render')) continue;
      inputs.add(RadioInput(name: name, id: id));
    }
    return inputs;
  }

  /// The `gst-launch-1.0` arguments for the input [inputId]: to stdout (for the
  /// WebSocket) or to [rtmpUrl]. Visible for tests.
  static List<String> pipeline(String inputId, {String? rtmpUrl}) => [
    '-q', // gst-launch's own messages would otherwise mix into the FLV on stdout.
    'wasapi2src', 'device=$inputId', 'low-latency=true',
    '!', 'audioconvert', '!', 'audioresample',
    '!', 'audio/x-raw,rate=48000,channels=2',
    '!', 'avenc_aac', 'bitrate=128000',
    '!', 'aacparse',
    '!', 'flvmux', 'streamable=true',
    if (rtmpUrl == null) ...['!', 'fdsink', 'fd=1', 'sync=false'] else ...['!', 'rtmp2sink', 'location=$rtmpUrl'],
  ];

  Future<void> start(RadioInput input, RadioPublishTarget target) async {
    await stop();
    _stopping = false;
    _bytes = 0;
    _stderr.clear();
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) {
      throw const FileSystemException('GStreamer is not installed with this app');
    }
    final String? ws = target.wsUrl;
    final Process process = await Process.start(
      '$bin\\gst-launch-1.0.exe',
      pipeline(input.id, rtmpUrl: ws == null ? target.rtmpUrl : null),
      environment: MixerEngineLauncher.gstreamerEnvironment(),
    );
    _process = process;
    process.stderr.transform(const SystemEncoding().decoder).listen((chunk) {
      _stderr.add(chunk.trim());
      if (_stderr.length > 10) _stderr.removeAt(0);
    });

    if (ws != null) {
      final WebSocketChannel socket = WebSocketChannel.connect(Uri.parse(ws));
      _socket = socket;
      try {
        await socket.ready;
      } on Object {
        await stop();
        throw const SocketException("Couldn't reach the media server");
      }
      _stdout = process.stdout.listen((chunk) {
        _bytes += chunk.length;
        socket.sink.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
      });
      socket.stream.listen(
        (_) {},
        onDone: () => _ended('The connection to the media server closed'),
        onError: (_) => _ended('The connection to the media server dropped'),
      );
    } else {
      // RTMP straight from GStreamer: nothing comes back on stdout.
      _stdout = process.stdout.listen((_) {});
    }
    unawaited(process.exitCode.then((code) {
      if (_process == process) {
        final String detail = _stderr.isEmpty ? '' : ' (${_stderr.last})';
        _ended(code == 0 ? 'The microphone stopped' : 'The microphone could not be captured$detail');
      }
    }));
  }

  void _ended(String reason) {
    if (_stopping || _process == null) return;
    unawaited(stop());
    onEnded(reason);
  }

  Future<void> stop() async {
    _stopping = true;
    final Process? process = _process;
    _process = null;
    await _stdout?.cancel();
    _stdout = null;
    await _socket?.sink.close();
    _socket = null;
    process?.kill();
  }
}
