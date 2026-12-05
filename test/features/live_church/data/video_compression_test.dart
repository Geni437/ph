import 'dart:async';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/data/media_compressor.dart';
import 'package:kingdom_platform/features/live_production/data/mixer_engine_launcher.dart';

const String _landscape = '''
Properties:
  Duration: 0:00:06.000000000
  Seekable: yes
  Tags:
      audio codec: MPEG-4 AAC audio
  container #0: video/quicktime, variant=(string)iso
    video #1: video/x-h264, stream-format=(string)avc, width=(int)1920, height=(int)1080
      Tags:
        video codec: H.264 / AVC
      Width: 1920
      Height: 1080
      Bitrate: 8167689
    audio #2: audio/mpeg, mpegversion=(int)4, rate=(int)44100, channels=(int)1
      Bitrate: 69443
''';

const String _phone = '''
  Duration: 1:02:03.500000000
  container #0: video/quicktime, variant=(string)iso
    video #1: video/x-h264, stream-format=(string)avc
      Tags:
        image orientation: rotate-270
      Width: 1920
      Height: 1080
''';

const String _songWithCover = '''
  Duration: 0:03:30.000000000
  container #0: application/x-id3
    audio #1: audio/mpeg, mpegversion=(int)1, layer=(int)3
    video #2: image/jpeg, width=(int)600, height=(int)600
      Width: 600
      Height: 600
''';

void main() {
  group('reading gst-discoverer', () {
    test('a landscape video with sound', () {
      final VideoInfo info = parseDiscovererOutput(_landscape)!;
      expect((info.width, info.height, info.rotation, info.hasAudio), (1920, 1080, 0, true));
      expect(info.duration, const Duration(seconds: 6));
    });

    test('a phone video turned on its side, without sound', () {
      final VideoInfo info = parseDiscovererOutput(_phone)!;
      expect((info.width, info.height, info.rotation, info.hasAudio), (1920, 1080, 270, false));
      expect(info.duration, const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 500));
    });

    test('a song with cover art is not a video', () {
      expect(parseDiscovererOutput(_songWithCover), isNull);
    });
  });

  group('what gets compressed', () {
    VideoInfo video(int w, int h, {int rotation = 0, int seconds = 60}) => VideoInfo(
      width: w,
      height: h,
      rotation: rotation,
      hasAudio: true,
      duration: Duration(seconds: seconds),
    );
    int bytesAt(double mbits, int seconds) => (mbits * 1000000 / 8 * seconds).round();

    test('1080p comes down to 720p', () {
      expect(planVideoCompression(video(1920, 1080), bytesAt(8, 60)), (width: 1280, height: 720));
    });

    test('a portrait phone video keeps its shape, upright', () {
      expect(planVideoCompression(video(1920, 1080, rotation: 270), bytesAt(8, 60)), (width: 720, height: 1280));
      expect(planVideoCompression(video(1080, 1920), bytesAt(8, 60)), (width: 720, height: 1280));
    });

    test('4:3 and odd sizes come out with even sides', () {
      expect(planVideoCompression(video(1440, 1080), bytesAt(8, 60)), (width: 960, height: 720));
      expect(planVideoCompression(video(1918, 1080), bytesAt(8, 60)), (width: 1278, height: 720));
    });

    test('720p at a modest bitrate is uploaded as it is', () {
      expect(planVideoCompression(video(1280, 720), bytesAt(2.5, 60)), isNull);
      expect(planVideoCompression(video(640, 360), bytesAt(1, 60)), isNull);
    });

    test('720p at a high bitrate keeps its size but is re-encoded smaller', () {
      expect(planVideoCompression(video(1280, 720), bytesAt(6, 60)), (width: 1280, height: 720));
    });
  });

  // The real thing, with the GStreamer the app ships: a 1080p clip becomes a
  // smaller 720p one with its sound.
  final String? bin = MixerEngineLauncher.gstreamerBinDir();
  test(
    'a 1080p clip is compressed to 720p with sound',
    () async {
      final Directory dir = Directory.systemTemp.createTempSync('compress-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final String source = '${dir.path}/My sermon 1080p.mp4';
      final ProcessResult made = Process.runSync('ffmpeg', [
        '-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc2=size=1920x1080:rate=30:duration=5', //
        '-f', 'lavfi', '-i', 'sine=frequency=440:duration=5', '-c:v', 'libx264', '-b:v', '8M', '-c:a', 'aac',
        '-shortest', source,
      ]);
      expect(made.exitCode, 0, reason: '${made.stderr}');

      final List<double> progress = [];
      final XFile? out = await GstreamerVideoCompressor(outputDir: () async => dir).compress(
        XFile(source),
        name: 'item-1',
        onProgress: progress.add,
        cancelled: Completer<void>().future,
      );
      expect(out, isNotNull);
      expect(await out!.length(), lessThan(File(source).lengthSync() ~/ 2));
      final ProcessResult probe = Process.runSync('$bin/gst-discoverer-1.0.exe', ['-v', out.path]);
      final VideoInfo info = parseDiscovererOutput(probe.stdout as String)!;
      expect((info.width, info.height, info.hasAudio), (1280, 720, true));
      expect(progress, isNotEmpty);
      expect(progress.last, closeTo(1, 0.01));
    },
    skip: bin == null ? 'GStreamer is not installed' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
    'cancelling stops GStreamer and leaves no file behind',
    () async {
      final Directory dir = Directory.systemTemp.createTempSync('compress-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final String source = '${dir.path}/long.mp4';
      Process.runSync('ffmpeg', [
        '-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'testsrc2=size=1920x1080:rate=30:duration=120', //
        '-c:v', 'libx264', '-preset', 'ultrafast', '-b:v', '8M', source,
      ]);
      final Completer<void> cancel = Completer<void>();
      final Future<XFile?> result = GstreamerVideoCompressor(outputDir: () async => dir).compress(
        XFile(source),
        name: 'item-2',
        onProgress: (p) {
          if (p > 0 && !cancel.isCompleted) cancel.complete();
        },
        cancelled: cancel.future,
      );
      expect(await result, isNull);
      expect(File('${dir.path}/item-2.mp4').existsSync(), isFalse);
    },
    skip: bin == null ? 'GStreamer is not installed' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
