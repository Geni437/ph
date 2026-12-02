import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/live_church/domain/entities/radio.dart';
import 'package:kingdom_platform/features/live_production/data/radio_mic_broadcaster.dart';

// Trimmed real output of `gst-device-monitor-1.0 Audio/Source` on Windows.
const String _monitorOutput = '''
Probing devices...

Device found:

        name  : Microphone Array (Realtek(R) Audio)
        class : Audio/Source
        caps  : audio/x-raw, format=F32LE, layout=interleaved, rate=48000, channels=2
        properties:
                device.api = wasapi2
                device.id = {0.0.1.00000000}.{e20645c5-9bab-431f-9d28-79007dc5be8e}
                wasapi2.device.loopback = false

Device found:

        name  : Speakers (Realtek(R) Audio)
        class : Audio/Source
        properties:
                device.id = {0.0.0.00000000}.{18b660be-db8b-4eca-b068-475a3574f877}
                wasapi2.device.loopback = true

Device found:

        name  : Default Audio Render Device
        class : Audio/Source
        properties:
                device.id = {E6327CAD-DCEC-4949-AE8A-991E976A79D2}

Device found:

        name  : Line In (Behringer UMC204HD)
        class : Audio/Source
        properties:
                device.id = {0.0.1.00000000}.{aaaa}
''';

void main() {
  group('radio microphone', () {
    test('lists microphones and sound-desk inputs, not what the speakers play', () {
      final List<RadioInput> inputs = RadioMicBroadcaster.parseDeviceMonitor(_monitorOutput);
      expect(inputs.map((i) => i.name), ['Microphone Array (Realtek(R) Audio)', 'Line In (Behringer UMC204HD)']);
      expect(inputs.first.id, '{0.0.1.00000000}.{e20645c5-9bab-431f-9d28-79007dc5be8e}');
    });

    test('encodes AAC in FLV to stdout for the WebSocket, or straight to RTMP', () {
      final List<String> ws = RadioMicBroadcaster.pipeline('{mic}');
      expect(ws.first, '-q');
      expect(ws, containsAllInOrder(['wasapi2src', 'device={mic}', 'avenc_aac', 'flvmux', 'fdsink']));
      final List<String> rtmp = RadioMicBroadcaster.pipeline('{mic}', rtmpUrl: 'rtmp://relay/live/radio?sign=1-x');
      expect(rtmp.last, 'location=rtmp://relay/live/radio?sign=1-x');
      expect(rtmp, isNot(contains('fdsink')));
    });
  });

  group('radio programme', () {
    final weekly = RadioScheduleEntry.fromJson({
      'id': 'a',
      'title': 'Evening Prayer',
      'is_live': true,
      'day_of_week': 2,
      'start_time': '19:30:00',
      'duration_minutes': 60,
    });
    final once = RadioScheduleEntry.fromJson({
      'id': 'b',
      'title': 'Christmas Special',
      'is_live': false,
      'media_item_id': 'm',
      'media_title': 'Carols 2026',
      'air_date': '2026-12-25',
      'start_time': '08:00:00',
      'duration_seconds': 3600,
    });

    test('a weekly slot airs on its weekday, a one-off on its date', () {
      expect(weekly.airsOn(DateTime(2026, 12, 1)), isTrue); // a Tuesday
      expect(weekly.airsOn(DateTime(2026, 12, 2)), isFalse);
      expect(once.airsOn(DateTime(2026, 12, 25)), isTrue);
      expect(once.airsOn(DateTime(2026, 12, 26)), isFalse);
    });

    test('start and length come from the slot or the recording', () {
      expect(weekly.startMinutes, 19 * 60 + 30);
      expect(weekly.length, const Duration(minutes: 60));
      expect(once.length, const Duration(hours: 1));
      expect(once.mediaTitle, 'Carols 2026');
    });

    test('what is on now: live kinds, and off when the station is not reporting', () {
      final RadioNow live = RadioNow.fromJson({
        'kind': 'studio',
        'title': 'Sunday Service',
        'followStudio': true,
        'listenUrl': 'https://media-live.example/hls/radio/channel/index.m3u8',
        'startedAt': '2026-12-06T08:00:00Z',
      });
      expect(live.kind, RadioOnAirKind.studio);
      expect(live.kind.isLive, isTrue);
      expect(live.followStudio, isTrue);
      expect(RadioNow.fromJson({'kind': 'something-new'}).kind, RadioOnAirKind.off);
    });
  });
}
