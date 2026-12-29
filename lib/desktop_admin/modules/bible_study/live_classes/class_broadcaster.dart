import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../features/live_production/data/mixer_engine_launcher.dart';
import '../../../../features/live_production/data/radio_mic_broadcaster.dart';

/// A camera on this PC, as Media Foundation sees it.
class ClassCamera {
  const ClassCamera({required this.name, required this.path});
  final String name;
  final String path;
}

/// The speaking member's voice, fed to GStreamer's stdin every 20 ms:
/// their next frame, or silence. At most half a second waits in line.
class SpeakerFeed {
  static const int frameBytes = 640;
  static const int maxQueue = 25;
  final Queue<Uint8List> _q = Queue<Uint8List>();
  static final Uint8List _silence = Uint8List(frameBytes);

  int get queued => _q.length;

  void push(Uint8List frame) {
    if (frame.length != frameBytes) return;
    _q.add(frame);
    while (_q.length > maxQueue) {
      _q.removeFirst();
    }
  }

  Uint8List next() => _q.isEmpty ? _silence : _q.removeFirst();

  void clear() => _q.clear();
}

/// What the classroom needs from the broadcast, so tests can stand in for it.
abstract class ClassMedia {
  SpeakerFeed get feed;
  bool get isRunning;
  Future<void> start({
    required ClassCamera camera,
    required RadioInput mic,
    required String rtmpUrl,
    String? wsUrl,
    bool preview,
  });
  Future<void> stop();
}

/// Sends a live class to our relay at `live/class-<key>`: the camera at
/// 640x360 (~450 kbit/s, a keyframe every second for short HLS segments),
/// the teacher's microphone, and the accepted member's voice mixed in. The
/// member's voice also plays on this PC so the teacher hears them at once.
/// GStreamer is the copy that ships with the Studio engine.
class ClassBroadcaster implements ClassMedia {
  ClassBroadcaster({required this.onEnded});

  /// Called once when the broadcast stops by itself, with why.
  final void Function(String reason) onEnded;

  Process? _process;
  WebSocketChannel? _socket;
  StreamSubscription<List<int>>? _stdout;
  Timer? _pace;
  bool _stopping = false;
  int _bytes = 0;
  final List<String> _stderr = [];
  @override
  final SpeakerFeed feed = SpeakerFeed();

  @override
  bool get isRunning => _process != null;
  int get bytesSent => _bytes;

  static Future<List<ClassCamera>> listCameras() async {
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) return const [];
    final ProcessResult r = await Process.run(
      '$bin\\gst-device-monitor-1.0.exe',
      ['Video/Source'],
      environment: MixerEngineLauncher.gstreamerEnvironment(),
    );
    return parseCameras(r.stdout as String);
  }

  static Future<List<RadioInput>> listMicrophones() => RadioMicBroadcaster.listInputs();

  /// Parses `gst-device-monitor-1.0 Video/Source`, keeping the Media
  /// Foundation entries (they carry `device.path`). Visible for tests.
  static List<ClassCamera> parseCameras(String output) {
    final List<ClassCamera> out = [];
    for (final String block in output.split('Device found:').skip(1)) {
      final String? name = RegExp(r'^\s*name\s*:\s*(.+)$', multiLine: true).firstMatch(block)?.group(1)?.trim();
      final String? path = RegExp(r'^\s*device\.path\s*=\s*(.+)$', multiLine: true).firstMatch(block)?.group(1)?.trim();
      if (name == null || path == null) continue;
      out.add(ClassCamera(name: name, path: path));
    }
    return out;
  }

  static String _quoted(String s) => '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

  /// The `gst-launch-1.0` arguments. Visible for tests.
  static List<String> pipeline({
    required String cameraPath,
    required String micId,
    String? rtmpUrl,
    bool preview = false,
  }) =>
      [
        '-q', // gst-launch's own messages would otherwise mix into the FLV.
        'mfvideosrc', 'device-path=${_quoted(cameraPath)}',
        '!', 'videoconvert', '!', 'videoscale', '!', 'videorate',
        '!', 'video/x-raw,width=640,height=360,framerate=24/1',
        if (preview) ...['!', 'tee', 'name=v', 'v.', '!', 'queue', 'leaky=downstream', 'max-size-buffers=2', '!', 'd3d11videosink', 'sync=false', 'v.'],
        '!', 'queue',
        '!', 'x264enc', 'tune=zerolatency', 'speed-preset=veryfast', 'bitrate=450', 'key-int-max=24', 'bframes=0',
        '!', 'video/x-h264,profile=baseline', '!', 'h264parse', '!', 'queue', '!', 'mux.',
        'wasapi2src', 'device=$micId', 'low-latency=true',
        '!', 'audioconvert', '!', 'audioresample', '!', 'audio/x-raw,rate=48000,channels=1', '!', 'queue', '!', 'mix.',
        'fdsrc', 'fd=0', 'do-timestamp=true',
        '!', 'rawaudioparse', 'use-sink-caps=false', 'format=pcm', 'pcm-format=s16le', 'sample-rate=16000', 'num-channels=1',
        '!', 'audioconvert', '!', 'audioresample', '!', 'audio/x-raw,rate=48000,channels=1', '!', 'tee', 'name=s',
        's.', '!', 'queue', '!', 'mix.',
        's.', '!', 'queue', '!', 'audioconvert', '!', 'wasapi2sink', 'low-latency=true',
        'audiomixer', 'name=mix', '!', 'audioconvert', '!', 'audio/x-raw,rate=48000,channels=2',
        '!', 'avenc_aac', 'bitrate=64000', '!', 'aacparse', '!', 'queue', '!', 'mux.',
        'flvmux', 'name=mux', 'streamable=true',
        if (rtmpUrl == null) ...['!', 'fdsink', 'fd=1', 'sync=false'] else ...['!', 'rtmp2sink', 'location=$rtmpUrl'],
      ];

  @override
  Future<void> start({
    required ClassCamera camera,
    required RadioInput mic,
    required String rtmpUrl,
    String? wsUrl,
    bool preview = true,
  }) async {
    await stop();
    _stopping = false;
    _bytes = 0;
    _stderr.clear();
    feed.clear();
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) throw const FileSystemException('GStreamer is not installed with this app');
    final Process p = await Process.start(
      '$bin\\gst-launch-1.0.exe',
      pipeline(cameraPath: camera.path, micId: mic.id, rtmpUrl: wsUrl == null ? rtmpUrl : null, preview: preview),
      environment: MixerEngineLauncher.gstreamerEnvironment(),
    );
    if (_stopping) {
      // stop() ran while GStreamer was launching.
      p.kill();
      return;
    }
    _process = p;
    p.stderr.transform(const SystemEncoding().decoder).listen((chunk) {
      _stderr.add(chunk.trim());
      if (_stderr.length > 10) _stderr.removeAt(0);
    });
    // The member's voice (or silence) every 20 ms, against the clock.
    final Stopwatch clock = Stopwatch()..start();
    int sent = 0;
    _pace = Timer.periodic(const Duration(milliseconds: 20), (_) {
      final int due = clock.elapsedMilliseconds ~/ 20;
      for (int n = 0; sent < due && n < 10; n++, sent++) {
        try {
          p.stdin.add(feed.next());
        } on Object {
          return;
        }
      }
      sent = due;
    });
    if (wsUrl != null) {
      final WebSocketChannel socket = WebSocketChannel.connect(Uri.parse(wsUrl));
      _socket = socket;
      try {
        await socket.ready;
      } on Object {
        await stop();
        throw const SocketException("Couldn't reach the media server");
      }
      _stdout = p.stdout.listen((chunk) {
        _bytes += chunk.length;
        socket.sink.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
      });
      socket.stream.listen(
        (_) {},
        onDone: () => _ended('The connection to the media server closed'),
        onError: (_) => _ended('The connection to the media server dropped'),
      );
    } else {
      _stdout = p.stdout.listen((_) {});
    }
    unawaited(p.exitCode.then((code) {
      if (_process == p) {
        final String detail = _stderr.isEmpty ? '' : ' (${_stderr.last})';
        _ended(code == 0 ? 'The camera stopped' : 'The camera or microphone could not be captured$detail');
      }
    }));
  }

  void _ended(String reason) {
    if (_stopping || _process == null) return;
    unawaited(stop());
    onEnded(reason);
  }

  @override
  Future<void> stop() async {
    _stopping = true;
    _pace?.cancel();
    _pace = null;
    final Process? p = _process;
    _process = null;
    await _stdout?.cancel();
    _stdout = null;
    await _socket?.sink.close();
    _socket = null;
    p?.kill();
    feed.clear();
  }
}
