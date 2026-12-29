import 'dart:async';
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

/// Cuts whole JPEG pictures (FF D8 … FF D9) out of a byte stream that arrives
/// in arbitrary chunks, for the in-app camera preview.
class JpegSplitter {
  JpegSplitter(this.onFrame);
  final void Function(Uint8List jpeg) onFrame;
  final BytesBuilder _buf = BytesBuilder(copy: false);

  /// Past this without a whole picture the stream is garbage: start over.
  static const int _maxBytes = 4 * 1024 * 1024;

  void add(List<int> chunk) {
    _buf.add(chunk);
    Uint8List data = _buf.takeBytes();
    int start = _soi(data, 0);
    while (start != -1 && start + 1 < data.length) {
      final int end = _eoi(data, start + 2);
      if (end == -1) break;
      onFrame(Uint8List.fromList(Uint8List.sublistView(data, start, end + 2)));
      start = _soi(data, end + 2);
    }
    if (start == -1) return;
    data = Uint8List.sublistView(data, start);
    if (data.length < _maxBytes) _buf.add(data);
  }

  /// Where the next picture starts; a lone trailing FF is kept, it may be one.
  static int _soi(Uint8List d, int from) {
    for (int i = from; i + 1 < d.length; i++) {
      if (d[i] == 0xFF && d[i + 1] == 0xD8) return i;
    }
    return from < d.length && d.last == 0xFF ? d.length - 1 : -1;
  }

  static int _eoi(Uint8List d, int from) {
    for (int i = from; i + 1 < d.length; i++) {
      if (d[i] == 0xFF && d[i + 1] == 0xD9) return i;
    }
    return -1;
  }
}

/// Mixes the teacher's mic (48 kHz mono s16le, it sets the pace) with the
/// speaking member's voice (16 kHz mono s16le, 20 ms frames, raised to
/// 48 kHz). Either can be muted at once, without touching GStreamer.
class ClassAudioMixer {
  bool micMuted = false;
  bool speakerMuted = false;

  /// Half a second of the speaker may wait; older sound is dropped.
  static const int maxSpeakerSamples = 24000;

  final List<int> _speaker = [];
  int _prev = 0;
  int? _oddByte;

  int get speakerQueued => _speaker.length;

  void addSpeaker(Uint8List frame) {
    if (speakerMuted) return;
    final ByteData b = ByteData.sublistView(frame);
    if (_speaker.isEmpty && frame.length >= 2) _prev = b.getInt16(0, Endian.little);
    for (int i = 0; i + 1 < frame.length; i += 2) {
      final int s = b.getInt16(i, Endian.little);
      _speaker
        ..add(_prev + (s - _prev) ~/ 3)
        ..add(_prev + (s - _prev) * 2 ~/ 3)
        ..add(s);
      _prev = s;
    }
    if (_speaker.length > maxSpeakerSamples) _speaker.removeRange(0, _speaker.length - maxSpeakerSamples);
  }

  /// One chunk of the teacher's mic in, the same length of mixed sound out.
  Uint8List mix(List<int> micChunk) {
    final List<int> bytes = _oddByte == null ? micChunk : [_oddByte!, ...micChunk];
    _oddByte = bytes.length.isOdd ? bytes.last : null;
    final int n = bytes.length ~/ 2;
    final ByteData out = ByteData(n * 2);
    final int take = n < _speaker.length ? n : _speaker.length;
    for (int i = 0; i < n; i++) {
      final int mic = micMuted ? 0 : _s16(bytes[i * 2] | (bytes[i * 2 + 1] << 8));
      final int sp = i < take && !speakerMuted ? _speaker[i] : 0;
      out.setInt16(i * 2, (mic + sp).clamp(-32768, 32767), Endian.little);
    }
    _speaker.removeRange(0, take);
    return out.buffer.asUint8List();
  }

  void clear() {
    _speaker.clear();
    _oddByte = null;
  }

  static int _s16(int v) => v >= 0x8000 ? v - 0x10000 : v;
}

/// What the classroom needs from the camera and sound, so tests can stand in.
abstract class ClassMedia {
  /// The camera as JPEG pictures (about 12 a second), for the in-app preview.
  Stream<Uint8List> get frames;

  /// On air (publishing to the relay).
  bool get isRunning;

  bool get micMuted;
  set micMuted(bool v);
  bool get speakerMuted;
  set speakerMuted(bool v);

  /// The accepted member's voice: 16 kHz mono s16le, 20 ms frames.
  void pushSpeaker(Uint8List frame);

  /// Camera to the app only, before going live.
  Future<void> startPreview(ClassCamera camera);

  Future<void> start({
    required ClassCamera camera,
    required RadioInput mic,
    required String rtmpUrl,
    String? wsUrl,
  });

  Future<void> stop();
}

/// Runs a live class on this PC with the GStreamer that ships with the app:
///   video process  camera → 640x360 H.264 + the app's mixed sound → FLV to
///                  our relay (`live/class-…`), and JPEG pictures to the app
///   audio helper   the teacher's mic out to the app; the speaking member's
///                  voice in, played on this PC
/// The app mixes the two voices ([ClassAudioMixer]) so either mutes at once.
class ClassBroadcaster implements ClassMedia {
  ClassBroadcaster({required this.onEnded});

  /// Called once when the camera or the broadcast stops by itself, with why.
  final void Function(String reason) onEnded;

  final StreamController<Uint8List> _frames = StreamController<Uint8List>.broadcast();
  final ClassAudioMixer _mixer = ClassAudioMixer();
  Process? _video;
  Process? _audio;
  ServerSocket? _previewServer;
  WebSocketChannel? _socket;
  final List<StreamSubscription<Object?>> _subs = [];
  bool _live = false;
  int _gen = 0;
  int _bytes = 0;
  final List<String> _stderr = [];

  @override
  Stream<Uint8List> get frames => _frames.stream;

  @override
  bool get isRunning => _live;

  int get bytesSent => _bytes;

  @override
  bool get micMuted => _mixer.micMuted;
  @override
  set micMuted(bool v) => _mixer.micMuted = v;

  @override
  bool get speakerMuted => _mixer.speakerMuted;
  @override
  set speakerMuted(bool v) => _mixer.speakerMuted = v;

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

  static List<String> _camera(String path) => [
        'mfvideosrc', 'device-path=${_quoted(path)}',
        '!', 'videoconvert', '!', 'videoscale', '!', 'videorate',
        '!', 'video/x-raw,width=640,height=360,framerate=24/1',
      ];

  static List<String> _jpegTo(int port) => [
        'queue', 'leaky=downstream', 'max-size-buffers=2',
        '!', 'videorate', 'drop-only=true', '!', 'video/x-raw,framerate=12/1',
        '!', 'jpegenc', 'quality=70', '!', 'tcpclientsink', 'host=127.0.0.1', 'port=$port', 'sync=false',
      ];

  /// Camera to the app only. Visible for tests.
  static List<String> previewPipeline({required String cameraPath, required int previewPort}) =>
      ['-q', ..._camera(cameraPath), '!', ..._jpegTo(previewPort)];

  /// On air: camera to the app and to the stream, sound from stdin (48 kHz
  /// mono, mixed by the app). Visible for tests.
  static List<String> livePipeline({required String cameraPath, required int previewPort, String? rtmpUrl}) => [
        '-q', // gst-launch's own messages would otherwise mix into the FLV.
        ..._camera(cameraPath), '!', 'tee', 'name=v',
        'v.', '!', ..._jpegTo(previewPort),
        'v.', '!', 'queue',
        '!', 'x264enc', 'tune=zerolatency', 'speed-preset=veryfast', 'bitrate=450', 'key-int-max=24', 'bframes=0',
        '!', 'video/x-h264,profile=baseline', '!', 'h264parse', '!', 'queue', '!', 'mux.',
        'fdsrc', 'fd=0', 'do-timestamp=true',
        '!', 'rawaudioparse', 'use-sink-caps=false', 'format=pcm', 'pcm-format=s16le', 'sample-rate=48000', 'num-channels=1',
        '!', 'audioconvert', '!', 'audioresample', '!', 'audio/x-raw,rate=48000,channels=2',
        '!', 'avenc_aac', 'bitrate=64000', '!', 'aacparse', '!', 'queue', '!', 'mux.',
        'flvmux', 'name=mux', 'streamable=true',
        if (rtmpUrl == null) ...['!', 'fdsink', 'fd=1', 'sync=false'] else ...['!', 'rtmp2sink', 'location=$rtmpUrl'],
      ];

  /// The teacher's mic out on stdout; the speaker's voice in on stdin, played
  /// on this PC. Visible for tests.
  static List<String> audioPipeline({required String micId}) => [
        '-q',
        'wasapi2src', 'device=$micId', 'low-latency=true',
        '!', 'audioconvert', '!', 'audioresample', '!', 'audio/x-raw,format=S16LE,rate=48000,channels=1',
        '!', 'fdsink', 'fd=1', 'sync=false',
        'fdsrc', 'fd=0', 'do-timestamp=true',
        '!', 'rawaudioparse', 'use-sink-caps=false', 'format=pcm', 'pcm-format=s16le', 'sample-rate=16000', 'num-channels=1',
        '!', 'audioconvert', '!', 'audioresample', '!', 'wasapi2sink', 'low-latency=true', 'async=false',
      ];

  String get _bin {
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) throw const FileSystemException('GStreamer is not installed with this app');
    return bin;
  }

  Future<int> _openPreview() async {
    final ServerSocket server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _previewServer = server;
    _subs.add(server.listen((client) {
      final JpegSplitter split = JpegSplitter((j) {
        if (!_frames.isClosed) _frames.add(j);
      });
      _subs.add(client.listen(split.add, onError: (_) {}, cancelOnError: true));
    }));
    return server.port;
  }

  Future<Process> _launch(List<String> args) async {
    final Process p = await Process.start('$_bin\\gst-launch-1.0.exe', args,
        environment: MixerEngineLauncher.gstreamerEnvironment());
    // A broken pipe when GStreamer exits must not become an app error.
    unawaited(p.stdin.done.catchError((Object _) {}));
    _subs.add(p.stderr.transform(const SystemEncoding().decoder).listen((chunk) {
      _stderr.add(chunk.trim());
      if (_stderr.length > 10) _stderr.removeAt(0);
    }));
    return p;
  }

  void _watchExit(Process p, int gen, String what) {
    unawaited(p.exitCode.then((code) {
      if (gen != _gen) return;
      final String detail = _stderr.isEmpty ? '' : ' (${_stderr.last})';
      _ended(code == 0 ? '$what stopped' : '$what could not be captured$detail');
    }));
  }

  @override
  Future<void> startPreview(ClassCamera camera) async {
    await stop();
    final int gen = _gen;
    final int port = await _openPreview();
    if (gen != _gen) return;
    final Process p = await _launch(previewPipeline(cameraPath: camera.path, previewPort: port));
    if (gen != _gen) {
      p.kill();
      return;
    }
    _video = p;
    _subs.add(p.stdout.listen((_) {}));
    _watchExit(p, gen, 'The camera');
  }

  @override
  Future<void> start({
    required ClassCamera camera,
    required RadioInput mic,
    required String rtmpUrl,
    String? wsUrl,
  }) async {
    await stop();
    final int gen = _gen;
    _bytes = 0;
    _stderr.clear();
    _mixer.clear();
    final int port = await _openPreview();
    final Process audio = await _launch(audioPipeline(micId: mic.id));
    if (gen != _gen) {
      audio.kill();
      return;
    }
    _audio = audio;
    final Process video =
        await _launch(livePipeline(cameraPath: camera.path, previewPort: port, rtmpUrl: wsUrl == null ? rtmpUrl : null));
    if (gen != _gen) {
      video.kill();
      return;
    }
    _video = video;
    // The teacher's mic sets the pace; each chunk goes on air mixed.
    _subs.add(audio.stdout.listen((chunk) {
      try {
        video.stdin.add(_mixer.mix(chunk));
      } on Object {
        // The video process is gone; its exit is reported below.
      }
    }));
    if (wsUrl != null) {
      final WebSocketChannel socket = WebSocketChannel.connect(Uri.parse(wsUrl));
      _socket = socket;
      try {
        await socket.ready;
      } on Object {
        await stop();
        throw const SocketException("Couldn't reach the media server");
      }
      if (gen != _gen) return;
      _subs
        ..add(video.stdout.listen((chunk) {
          _bytes += chunk.length;
          socket.sink.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
        }))
        ..add(socket.stream.listen(
          (_) {},
          onDone: () => _ended('The connection to the media server closed'),
          onError: (_) => _ended('The connection to the media server dropped'),
        ));
    } else {
      _subs.add(video.stdout.listen((_) {}));
    }
    _live = true;
    _watchExit(video, gen, 'The camera');
    _watchExit(audio, gen, 'The microphone');
  }

  @override
  void pushSpeaker(Uint8List frame) {
    if (!_live || _mixer.speakerMuted) return;
    _mixer.addSpeaker(frame);
    try {
      _audio?.stdin.add(frame);
    } on Object {
      // The helper is gone; its exit is reported.
    }
  }

  void _ended(String reason) {
    final bool wasRunning = _video != null || _audio != null;
    unawaited(stop());
    if (wasRunning) onEnded(reason);
  }

  @override
  Future<void> stop() async {
    _gen++;
    _live = false;
    final List<StreamSubscription<Object?>> subs = [..._subs];
    _subs.clear();
    final Process? v = _video;
    final Process? a = _audio;
    _video = null;
    _audio = null;
    v?.kill();
    a?.kill();
    for (final StreamSubscription<Object?> s in subs) {
      unawaited(s.cancel());
    }
    await _socket?.sink.close();
    _socket = null;
    await _previewServer?.close();
    _previewServer = null;
    _mixer.clear();
  }
}
