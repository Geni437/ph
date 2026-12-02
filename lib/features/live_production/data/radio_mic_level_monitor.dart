import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'mixer_engine_launcher.dart';

/// One reading of the microphone's loudness, in dBFS (0 = full scale,
/// about -60 = silence).
class MicLevel {
  const MicLevel({required this.rms, required this.peak});

  static const MicLevel silent = MicLevel(rms: -90, peak: -90);

  final double rms;
  final double peak;
}

/// Measures a sound input for the radio desk's meter, ten times a second.
/// It's a separate GStreamer process from the broadcast (WASAPI shares the
/// device), so the meter also works before going live, for a sound check.
class RadioMicLevelMonitor {
  Process? _process;
  final StreamController<MicLevel> _levels = StreamController<MicLevel>.broadcast();

  Stream<MicLevel> get levels => _levels.stream;

  /// The `gst-launch-1.0` arguments. Visible for tests.
  static List<String> pipeline(String inputId) => [
    '-m', // print bus messages, which carry the level readings
    'wasapi2src', 'device=$inputId', 'low-latency=true',
    '!', 'audioconvert',
    '!', 'level', 'interval=100000000', 'post-messages=true',
    '!', 'fakesink', 'sync=false',
  ];

  static final RegExp _rms = RegExp(r'rms=\(GValueArray\)<([^>]*)>');
  static final RegExp _peak = RegExp(r'peak=\(GValueArray\)<([^>]*)>');

  /// Parses one `gst-launch -m` line from the `level` element; null for any
  /// other message. Visible for tests.
  static MicLevel? parse(String line) {
    if (!line.contains('(element): level')) return null;
    final String? rms = _rms.firstMatch(line)?.group(1);
    final String? peak = _peak.firstMatch(line)?.group(1);
    if (rms == null || peak == null) return null;
    double loudest(String values) => values
        .split(',')
        .map((v) => double.tryParse(v.trim()) ?? -90)
        .map((v) => v.isFinite ? v : -90.0)
        .fold(-90, (a, b) => b > a ? b : a);
    return MicLevel(rms: loudest(rms), peak: loudest(peak));
  }

  /// Starts measuring [inputId], stopping any earlier measurement. Fails
  /// quietly (the meter just stays at silence) when GStreamer isn't there.
  Future<void> start(String inputId) async {
    await stop();
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) return;
    try {
      final Process process = await Process.start(
        '$bin\\gst-launch-1.0.exe',
        pipeline(inputId),
        environment: MixerEngineLauncher.gstreamerEnvironment(),
      );
      _process = process;
      unawaited(process.stderr.drain<void>());
      process.stdout.transform(const SystemEncoding().decoder).transform(const LineSplitter()).listen((line) {
        final MicLevel? level = parse(line);
        if (level != null && !_levels.isClosed) _levels.add(level);
      });
    } on ProcessException {
      _process = null;
    }
  }

  Future<void> stop() async {
    _process?.kill();
    _process = null;
    if (!_levels.isClosed) _levels.add(MicLevel.silent);
  }

  Future<void> dispose() async {
    await stop();
    await _levels.close();
  }
}
