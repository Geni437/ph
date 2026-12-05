import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cross_file/cross_file.dart';
import 'package:path_provider/path_provider.dart';

import '../../live_production/data/mixer_engine_launcher.dart';

/// Makes a smaller copy of a file before it is uploaded, where that loses
/// nothing viewers would see.
abstract interface class MediaCompressor {
  /// A smaller copy of [file] to upload in its place (named after [name]), or
  /// null to upload [file] as it is. Stops, returning null, once [cancelled]
  /// completes.
  Future<XFile?> compress(
    XFile file, {
    required String name,
    required void Function(double progress) onProgress,
    required Future<void> cancelled,
  });

  /// Deletes copies left by earlier runs, apart from [keep] (paths of copies
  /// still waiting to be uploaded).
  Future<void> removeLeftovers(Set<String> keep);
}

class NoCompression implements MediaCompressor {
  const NoCompression();

  @override
  Future<XFile?> compress(
    XFile file, {
    required String name,
    required void Function(double progress) onProgress,
    required Future<void> cancelled,
  }) async => null;

  @override
  Future<void> removeLeftovers(Set<String> keep) async {}
}

/// What gst-discoverer says about a video file.
class VideoInfo {
  const VideoInfo({
    required this.width,
    required this.height,
    required this.rotation,
    required this.hasAudio,
    required this.duration,
  });

  /// As stored; [rotation] (0, 90, 180 or 270) says how it is shown.
  final int width;
  final int height;
  final int rotation;
  final bool hasAudio;
  final Duration duration;
}

/// Reads `gst-discoverer-1.0 -v` output; null when the file has no video
/// (cover art on a song doesn't count).
VideoInfo? parseDiscovererOutput(String output) {
  String? kind;
  int? width;
  int? height;
  int rotation = 0;
  bool hasAudio = false;
  Duration duration = Duration.zero;
  final RegExp stream = RegExp(r'^\s*(\w+) #\d+: ([\w-]+)/');
  for (final String line in const LineSplitter().convert(output)) {
    final RegExpMatch? s = stream.firstMatch(line);
    if (s != null) {
      // Cover art shows up as a "video" stream of image/jpeg.
      kind = s.group(1) == 'video' && s.group(2) != 'video' ? 'image' : s.group(1);
      if (kind == 'audio') hasAudio = true;
      continue;
    }
    final RegExpMatch? d = RegExp(r'^\s*Duration: (\d+):(\d+):(\d+)\.(\d+)').firstMatch(line);
    if (d != null) {
      duration = Duration(
        hours: int.parse(d.group(1)!),
        minutes: int.parse(d.group(2)!),
        seconds: int.parse(d.group(3)!),
        microseconds: int.parse(d.group(4)!.padRight(6, '0').substring(0, 6)),
      );
      continue;
    }
    if (kind != 'video') continue;
    final RegExpMatch? w = RegExp(r'^\s*Width: (\d+)').firstMatch(line);
    final RegExpMatch? h = RegExp(r'^\s*Height: (\d+)').firstMatch(line);
    final RegExpMatch? r = RegExp(r'image orientation: rotate-(\d+)').firstMatch(line);
    if (w != null) width ??= int.parse(w.group(1)!);
    if (h != null) height ??= int.parse(h.group(1)!);
    if (r != null) rotation = int.parse(r.group(1)!);
  }
  if (width == null || height == null) return null;
  return VideoInfo(width: width, height: height, rotation: rotation, hasAudio: hasAudio, duration: duration);
}

/// The media server's best rendition is 720p at 1 Mbit/s (server/api
/// transcode.ts), so anything bigger is wasted on its slow line. Returns the
/// size (as shown, upright) to compress to, or null when the file is fine
/// as it is.
({int width, int height})? planVideoCompression(VideoInfo info, int fileBytes) {
  const int shortSide = 720;
  const double maxMbits = 3.5;
  final bool sideways = info.rotation == 90 || info.rotation == 270;
  final int w = sideways ? info.height : info.width;
  final int h = sideways ? info.width : info.height;
  final double seconds = info.duration.inMilliseconds / 1000;
  final double mbits = seconds > 0 ? fileBytes * 8 / seconds / 1000000 : 0;
  final int short = min(w, h);
  if (short <= shortSide && mbits <= maxMbits) return null;
  final double scale = short > shortSide ? shortSide / short : 1;
  int even(double v) => max(2, (v / 2).round() * 2);
  return (width: even(w * scale), height: even(h * scale));
}

/// Compresses video with the GStreamer the admin app ships (the sound desk's):
/// 720p H.264 at 2 Mbit/s with AAC sound, in MP4. The PC's hardware encoder
/// first, x264 if that fails.
class GstreamerVideoCompressor implements MediaCompressor {
  GstreamerVideoCompressor({Future<Directory> Function()? outputDir}) : _outputDir = outputDir ?? _defaultDir;

  final Future<Directory> Function() _outputDir;

  static const int videoKbps = 2000;
  static const List<String> _encoders = [
    'mfh264enc bitrate=$videoKbps',
    'x264enc bitrate=$videoKbps speed-preset=veryfast',
  ];

  static Future<Directory> _defaultDir() async =>
      Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}compressed-uploads');

  @override
  Future<XFile?> compress(
    XFile file, {
    required String name,
    required void Function(double progress) onProgress,
    required Future<void> cancelled,
  }) async {
    final String? bin = MixerEngineLauncher.gstreamerBinDir();
    if (bin == null) return null;
    final Map<String, String>? env = MixerEngineLauncher.gstreamerEnvironment();
    bool stop = false;
    Process? running;
    unawaited(
      cancelled.then((_) {
        stop = true;
        running?.kill();
      }),
    );

    final ProcessResult probe = await Process.run('$bin\\gst-discoverer-1.0.exe', ['-v', file.path], environment: env);
    final VideoInfo? info = parseDiscovererOutput(probe.stdout as String);
    if (info == null || stop) return null;
    final size = planVideoCompression(info, await file.length());
    if (size == null) return null;

    final Directory dir = await _outputDir();
    await dir.create(recursive: true);
    final File out = File('${dir.path}${Platform.pathSeparator}$name.mp4');
    final double total = info.duration.inMilliseconds / 1000;
    for (final String encoder in _encoders) {
      if (stop) break;
      final Process process = await Process.start(
        '$bin\\gst-launch-1.0.exe',
        _pipeline(file.path, out.path, size, encoder, audio: info.hasAudio),
        environment: env,
      );
      running = process;
      final StreamSubscription<String> progress = process.stdout
          .transform(const SystemEncoding().decoder)
          .transform(const LineSplitter())
          .listen((line) {
            final RegExpMatch? m = RegExp(r'(\d+) / (\d+) seconds').firstMatch(line);
            if (m == null) return;
            final double done = double.parse(m.group(1)!);
            final double of = total > 0 ? total : double.parse(m.group(2)!);
            if (of > 0) onProgress((done / of).clamp(0, 1));
          });
      unawaited(process.stderr.drain<void>());
      final int code = await process.exitCode;
      await progress.cancel();
      running = null;
      if (code == 0 && !stop && out.existsSync() && out.lengthSync() > 0) {
        onProgress(1);
        return XFile(out.path, name: '$name.mp4', mimeType: 'video/mp4');
      }
      if (out.existsSync()) await out.delete();
    }
    return null;
  }

  /// gst-launch joins its arguments and parses them again: paths are quoted,
  /// with forward slashes (a backslash would be read as an escape).
  static List<String> _pipeline(
    String input,
    String output,
    ({int width, int height}) size,
    String encoder, {
    required bool audio,
  }) {
    String quoted(String path) => '"${path.replaceAll(r'\', '/')}"';
    final String text = [
      'filesrc location=${quoted(input)} ! decodebin3 name=d',
      'd. ! queue ! videoflip video-direction=auto ! videoconvertscale',
      '! video/x-raw,width=${size.width},height=${size.height},pixel-aspect-ratio=1/1',
      '! progressreport update-freq=1 ! videoconvert ! $encoder ! h264parse ! queue ! mux.',
      if (audio) 'd. ! queue ! audioconvert ! audioresample ! avenc_aac bitrate=128000 ! aacparse ! queue ! mux.',
      'mp4mux name=mux faststart=true ! filesink location=${quoted(output)}',
    ].join(' ');
    return ['-e', ...text.split(' ')];
  }

  @override
  Future<void> removeLeftovers(Set<String> keep) async {
    final Directory dir = await _outputDir();
    if (!dir.existsSync()) return;
    for (final FileSystemEntity entity in dir.listSync()) {
      if (entity is File && !keep.contains(entity.path)) {
        await entity.delete().catchError((Object _) => entity);
      }
    }
  }
}
