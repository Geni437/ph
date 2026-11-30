import 'dart:io';
import 'dart:math';

/// Where a running engine can be reached, and how to stop it.
class MixerEngineEndpoint {
  MixerEngineEndpoint({required this.controlUri, this.process}) {
    final Process? p = process;
    if (p == null) return;
    // Unread pipes fill up and block the engine, so both are always drained;
    // the tail of its output explains an unexpected exit.
    for (final Stream<List<int>> stream in [p.stdout, p.stderr]) {
      stream.transform(const SystemEncoding().decoder).listen((chunk) {
        for (final line in chunk.split(RegExp(r'\r?\n'))) {
          if (line.trim().isEmpty) continue;
          recentLog.add(line);
          if (recentLog.length > 20) recentLog.removeAt(0);
        }
      });
    }
  }

  final Uri controlUri;

  /// Null when the engine wasn't launched by us (e.g. a test stand-in).
  final Process? process;

  final List<String> recentLog = [];
}

class MixerEngineNotInstalled implements Exception {
  const MixerEngineNotInstalled(this.searched);
  final List<String> searched;

  @override
  String toString() => 'kingdom_mixer.exe not found (looked in: ${searched.join(', ')})';
}

class MixerEngineFailedToStart implements Exception {
  const MixerEngineFailedToStart(this.reason);
  final String reason;

  @override
  String toString() => reason;
}

/// Starts `kingdom_mixer.exe` with a random launch key (PROTOCOL §2), so only
/// this app can drive it.
class MixerEngineLauncher {
  const MixerEngineLauncher({this.controlPort = 9001, this.cameraPort = 9000});

  /// Set at build time (`--dart-define=MIXER_ENGINE_PATH=...`) to override the search.
  static const String _configuredPath = String.fromEnvironment('MIXER_ENGINE_PATH');

  final int controlPort;
  final int cameraPort;

  List<String> candidatePaths() {
    if (_configuredPath.isNotEmpty) return [_configuredPath];
    final String exeDir = File(Platform.resolvedExecutable).parent.path;
    const String relative = r'mixer\target\release\kingdom_mixer.exe';
    return [
      // Installed: shipped next to the admin app.
      '$exeDir${Platform.pathSeparator}kingdom_mixer.exe',
      '$exeDir${Platform.pathSeparator}$relative',
      // Development: `flutter run` from the repo root.
      '${Directory.current.path}${Platform.pathSeparator}$relative',
    ];
  }

  Future<MixerEngineEndpoint> launch() async {
    final List<String> candidates = candidatePaths();
    final String? path = candidates.where((p) => File(p).existsSync()).firstOrNull;
    if (path == null) throw MixerEngineNotInstalled(candidates);

    final String key = _randomKey();
    final Process process;
    try {
      process = await Process.start(
        path,
        // --parent-pid: the engine quits when this app's process ends, so a
        // closed or crashed admin app never leaves an orphan holding the
        // camera/control ports.
        [
          '--control-port',
          '$controlPort',
          '--camera-port',
          '$cameraPort',
          '--launch-key',
          key,
          '--parent-pid',
          '$pid',
        ],
        environment: _gstreamerEnvironment(),
      );
    } on ProcessException catch (error) {
      throw MixerEngineFailedToStart('Could not start the mixer engine: ${error.message}');
    }
    return MixerEngineEndpoint(
      controlUri: Uri.parse('ws://127.0.0.1:$controlPort/control?key=$key'),
      process: process,
    );
  }

  /// The engine loads GStreamer's DLLs at start, so its `bin` folder must be on PATH.
  /// The installer's root variable or the default per-user location is used when present.
  static Map<String, String>? _gstreamerEnvironment() {
    final Map<String, String> env = Platform.environment;
    final List<String?> roots = [
      env['GSTREAMER_1_0_ROOT_MSVC_X86_64'],
      if (env['LOCALAPPDATA'] != null) '${env['LOCALAPPDATA']}\\Programs\\gstreamer\\1.0\\msvc_x86_64',
      r'C:\Program Files\gstreamer\1.0\msvc_x86_64',
    ];
    for (final String? root in roots) {
      if (root == null || root.isEmpty) continue;
      final String bin = '${root.replaceAll(RegExp(r'[\\/]+$'), '')}\\bin';
      if (File('$bin\\gstreamer-1.0-0.dll').existsSync()) {
        return {'PATH': '$bin;${env['PATH'] ?? ''}'};
      }
    }
    return null; // Rely on the system PATH.
  }

  static String _randomKey() {
    final Random random = Random.secure();
    return List.generate(32, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
}
