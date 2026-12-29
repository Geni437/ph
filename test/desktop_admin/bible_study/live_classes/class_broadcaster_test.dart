import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/desktop_admin/modules/bible_study/live_classes/class_broadcaster.dart';

const _monitor = r'''
Device found:

	name  : Integrated Camera
	class : Video/Source
	caps  : image/jpeg, width=1280, height=720, framerate=30/1
	properties:
		device.api = ksvideosrc
	gst-launch-1.0 ksvideosrc device-path='\\\\?\\usb#vid_04f2&pid_b681&mi_00#6&2ae55746&0&0000#{6994ad05}\\global' ! ...

Device found:

	name  : Integrated Camera
	class : Video/Source
	caps  : video/x-raw, format=NV12, width=1280, height=720, framerate=30/1
	properties:
		device.api = mediafoundation
		device.path = \\?\usb#vid_04f2&pid_b681&mi_00#6&2ae55746&0&0000#{e5323777}\global
		device.name = Integrated Camera
	gst-launch-1.0 mfvideosrc device-path='\\\\?\\usb#vid_04f2&pid_b681&mi_00#6&2ae55746&0&0000#{e5323777}\\global' ! ...

Device found:

	name  : Galaxy S20 5G (Windows Virtual Camera)
	class : Video/Source
	properties:
		device.path = \\?\swd#vcamdevapi#5d62#{e5323777}\{fcebba03}
	gst-launch-1.0 mfvideosrc device-path='\\\\?\\swd#vcamdevapi#5d62#{e5323777}\\{fcebba03}' ! ...
''';

void main() {
  test('cameras are the Media Foundation devices, one per camera', () {
    final cams = ClassBroadcaster.parseCameras(_monitor);
    expect(cams.map((c) => c.name), ['Integrated Camera', 'Galaxy S20 5G (Windows Virtual Camera)']);
    expect(cams.first.path, r'\\?\usb#vid_04f2&pid_b681&mi_00#6&2ae55746&0&0000#{e5323777}\global');
  });

  test('preview: the camera as JPEG frames to the app, nothing else', () {
    final line = ClassBroadcaster.previewPipeline(cameraPath: r'\\?\usb#cam\global', previewPort: 5123).join(' ');
    expect(line, contains(r'mfvideosrc device-path="\\\\?\\usb#cam\\global"'));
    expect(line, contains('jpegenc quality=70 ! tcpclientsink host=127.0.0.1 port=5123'));
    expect(line, isNot(contains('x264enc')));
    expect(line, isNot(contains('d3d11videosink')));
  });

  test('live: camera to the stream and to the app; the sound comes from the app', () {
    final args = ClassBroadcaster.livePipeline(cameraPath: 'c', previewPort: 5123);
    final line = args.join(' ');
    expect(args.first, '-q');
    expect(line, contains('video/x-raw,width=640,height=360,framerate=24/1 ! tee name=v'));
    expect(line, contains('tcpclientsink host=127.0.0.1 port=5123'));
    expect(line, contains('x264enc tune=zerolatency speed-preset=veryfast bitrate=450 key-int-max=24 bframes=0'));
    // Teacher + speaker, mixed by the app, on stdin.
    expect(line, contains('fdsrc fd=0 do-timestamp=true ! rawaudioparse use-sink-caps=false format=pcm pcm-format=s16le sample-rate=48000 num-channels=1'));
    expect(line, contains('avenc_aac bitrate=64000'));
    expect(line, isNot(contains('wasapi2src')));
    expect(line, isNot(contains('d3d11videosink')));
    expect(line, endsWith('flvmux name=mux streamable=true ! fdsink fd=1 sync=false'));
    expect(ClassBroadcaster.livePipeline(cameraPath: 'c', previewPort: 1, rtmpUrl: 'rtmp://r/live/k').join(' '),
        endsWith('rtmp2sink location=rtmp://r/live/k'));
  });

  test('audio helper: the mic out as 48 kHz mono, the speaker played on this PC', () {
    final line = ClassBroadcaster.audioPipeline(micId: '{MIC}').join(' ');
    expect(line, contains('wasapi2src device={MIC} low-latency=true'));
    expect(line, contains('audio/x-raw,format=S16LE,rate=48000,channels=1 ! fdsink fd=1 sync=false'));
    expect(line, contains('sample-rate=16000 num-channels=1'));
    // async=false: with no speaker yet, the sink must not hold the mic back.
    expect(line, contains('wasapi2sink low-latency=true async=false'));
  });

  test('JPEG frames are cut out of the byte stream, across chunks', () {
    final List<Uint8List> out = [];
    final JpegSplitter split = JpegSplitter(out.add);
    Uint8List jpeg(int fill) => Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, fill, fill, 0xFF, 0xD9]);
    final Uint8List both = Uint8List.fromList([1, 2, ...jpeg(5), ...jpeg(6)]);
    split
      ..add(both.sublist(0, 5))
      ..add(both.sublist(5, 13));
    expect(out, hasLength(1));
    split.add(both.sublist(13));
    expect(out, hasLength(2));
    expect(out[0], jpeg(5));
    expect(out[1], jpeg(6));
  });

  Uint8List pcm(List<int> samples) {
    final ByteData b = ByteData(samples.length * 2);
    for (int i = 0; i < samples.length; i++) {
      b.setInt16(i * 2, samples[i], Endian.little);
    }
    return b.buffer.asUint8List();
  }

  List<int> samplesOf(Uint8List bytes) {
    final ByteData b = ByteData.sublistView(bytes);
    return [for (int i = 0; i + 1 < bytes.length; i += 2) b.getInt16(i, Endian.little)];
  }

  test("the mixer passes the teacher's mic, or silence when muted", () {
    final ClassAudioMixer m = ClassAudioMixer();
    expect(samplesOf(m.mix(pcm([100, -100, 50]))), [100, -100, 50]);
    m.micMuted = true;
    expect(samplesOf(m.mix(pcm([100, -100, 50]))), [0, 0, 0]);
  });

  test('the speaker (16 kHz) is raised to 48 kHz and added, clipped', () {
    final ClassAudioMixer m = ClassAudioMixer()..addSpeaker(pcm(List.filled(320, 1000)));
    final List<int> out = samplesOf(m.mix(pcm(List.filled(960, 32000))));
    expect(out, hasLength(960));
    expect(out.every((s) => s == 32767), isTrue);
    // Used up: the next chunk is the mic alone.
    expect(samplesOf(m.mix(pcm([5, 5]))), [5, 5]);
  });

  test('a muted speaker is not mixed; too much waiting speaker sound is trimmed', () {
    final ClassAudioMixer m = ClassAudioMixer()
      ..speakerMuted = true
      ..addSpeaker(pcm(List.filled(320, 1000)));
    expect(samplesOf(m.mix(pcm([0, 0]))), [0, 0]);
    m.speakerMuted = false;
    for (int i = 0; i < 100; i++) {
      m.addSpeaker(pcm(List.filled(320, 1)));
    }
    expect(m.speakerQueued, lessThanOrEqualTo(ClassAudioMixer.maxSpeakerSamples));
  });

  test('a chunk with an odd byte keeps it for the next', () {
    final ClassAudioMixer m = ClassAudioMixer();
    final Uint8List two = pcm([300, 400]);
    expect(samplesOf(m.mix(two.sublist(0, 3))), [300]);
    expect(samplesOf(m.mix(two.sublist(3))), [400]);
  });
}
