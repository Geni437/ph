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

  /// [mode] `radio` starts the radio sound desk (PROTOCOL §4): its own
  /// control port and no camera port, so it runs beside the Studio's engine.
  Future<MixerEngineEndpoint> launch({String mode = 'studio'}) async {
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
          if (mode != 'studio') ...['--mode', mode],
          '--control-port',
          '$controlPort',
          if (mode == 'studio') ...['--camera-port', '$cameraPort'],
          '--launch-key',
          key,
          '--parent-pid',
          '$pid',
        ],
        environment: gstreamerEnvironment(),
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
  /// The copy the installer ships next to the app comes first; otherwise a
  /// separately installed GStreamer (its root variable or the default per-user
  /// location).
  ///
  /// Also used to run GStreamer's own tools (the radio microphone).
  static Map<String, String>? gstreamerEnvironment() {
    final Map<String, String> env = Platform.environment;
    final Map<String, String>? bundled = _bundledGstreamer(env);
    if (bundled != null) return bundled;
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

  /// `<app>\gstreamer`, as laid out by installer\windows_admin_setup.iss. Its
  /// plugins and plugin scanner are named explicitly, and it keeps its own
  /// plugin registry, so another GStreamer on the same PC can't get mixed in.
  static Map<String, String>? _bundledGstreamer(Map<String, String> env) {
    final String root = '${File(Platform.resolvedExecutable).parent.path}\\gstreamer';
    if (!File('$root\\bin\\gstreamer-1.0-0.dll').existsSync()) return null;
    final String cache = '${env['LOCALAPPDATA'] ?? root}\\Awaken Admin';
    Directory(cache).createSync(recursive: true);
    return {
      'PATH': '$root\\bin;${env['PATH'] ?? ''}',
      'GST_PLUGIN_SYSTEM_PATH_1_0': '$root\\lib\\gstreamer-1.0',
      'GST_PLUGIN_PATH_1_0': '',
      'GST_PLUGIN_SCANNER_1_0': '$root\\libexec\\gstreamer-1.0\\gst-plugin-scanner.exe',
      'GST_REGISTRY_1_0': '$cache\\gstreamer-registry.bin',
    };
  }

  /// The `bin` folder of the GStreamer the engine uses (bundled first), or
  /// null when none is installed.
  static String? gstreamerBinDir() {
    final String? path = gstreamerEnvironment()?['PATH'];
    if (path == null) return null;
    final String first = path.split(';').first;
    return File('$first\\gst-launch-1.0.exe').existsSync() ? first : null;
  }

  static String _randomKey() {
    final Random random = Random.secure();
    return List.generate(32, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }
}
