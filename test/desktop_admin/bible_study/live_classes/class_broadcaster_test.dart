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

  test('the pipeline: camera at 640x360 low bitrate, mic + speaker mixed, FLV out', () {
    final args = ClassBroadcaster.pipeline(cameraPath: r'\\?\usb#cam\global', micId: '{MIC}');
    final line = args.join(' ');
    expect(args.first, '-q');
    expect(line, contains(r'mfvideosrc device-path="\\\\?\\usb#cam\\global"'));
    expect(line, contains('video/x-raw,width=640,height=360,framerate=24/1'));
    expect(line, contains('x264enc tune=zerolatency speed-preset=veryfast bitrate=450 key-int-max=24 bframes=0'));
    expect(line, contains('wasapi2src device={MIC} low-latency=true'));
    // The speaker's voice comes in on stdin as 16 kHz mono and is both mixed
    // in and played to the teacher.
    expect(line, contains('fdsrc fd=0 do-timestamp=true ! rawaudioparse use-sink-caps=false format=pcm pcm-format=s16le sample-rate=16000 num-channels=1'));
    expect(line, contains('wasapi2sink low-latency=true'));
    expect(line, contains('audiomixer name=mix'));
    expect(line, contains('avenc_aac bitrate=64000'));
    expect(line, endsWith('flvmux name=mux streamable=true ! fdsink fd=1 sync=false'));
  });

  test('a preview window can be asked for', () {
    final line = ClassBroadcaster.pipeline(cameraPath: 'c', micId: 'm', preview: true).join(' ');
    expect(line, contains('d3d11videosink sync=false'));
  });

  test('the speaker feed is paced: a frame every 20 ms, silence when nobody speaks', () {
    final feed = SpeakerFeed();
    expect(feed.next().length, 640);
    expect(feed.next().every((b) => b == 0), isTrue);
    feed.push(Uint8List.fromList(List.filled(640, 7)));
    expect(feed.next().first, 7);
    expect(feed.next().first, 0);
    for (int i = 0; i < 60; i++) {
      feed.push(Uint8List(640));
    }
    expect(feed.queued, lessThanOrEqualTo(25), reason: 'at most half a second queued');
    feed.push(Uint8List(100));
    expect(feed.queued, lessThanOrEqualTo(25), reason: 'a short frame is dropped');
  });
}
