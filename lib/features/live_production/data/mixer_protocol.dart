import 'dart:convert';
import 'dart:typed_data';

/// Message shapes for the admin app ↔ `kingdom_mixer` control socket.
/// The contract is mixer/PROTOCOL.md §2; keep the two in step.

class MixerCamera {
  const MixerCamera({
    required this.deviceId,
    required this.name,
    required this.connected,
    required this.tier,
    this.batteryPct,
    this.tempC,
    this.kbps,
    this.audioLevelDb,
    this.isLocal = false,
    this.error,
    this.hasAudio = true,
  });

  factory MixerCamera.fromJson(Map<String, dynamic> json) => MixerCamera(
    deviceId: json['deviceId'] as String,
    name: (json['name'] as String?) ?? 'Camera',
    connected: (json['connected'] as bool?) ?? false,
    tier: (json['tier'] as String?) ?? 'low',
    batteryPct: (json['batteryPct'] as num?)?.toInt(),
    tempC: (json['tempC'] as num?)?.toDouble(),
    kbps: (json['kbps'] as num?)?.toInt(),
    audioLevelDb: (json['audioLevelDb'] as num?)?.toDouble(),
    isLocal: json['kind'] == 'local',
    error: json['error'] as String?,
    hasAudio: (json['hasAudio'] as bool?) ?? true,
  );

  /// A USB camera or capture card plugged into this PC, not a phone.
  final bool isLocal;

  /// Why a local camera isn't running (unplugged, in use by another app).
  final String? error;

  /// Whether a local camera was added with a sound source.
  final bool hasAudio;

  final String deviceId;
  final String name;
  final bool connected;
  final String tier;
  final int? batteryPct;
  final double? tempC;
  final int? kbps;
  final double? audioLevelDb;
}

class MixerOutput {
  const MixerOutput({
    required this.width,
    required this.height,
    required this.videoKbps,
    required this.audioKbps,
    required this.fps,
  });

  factory MixerOutput.fromJson(Map<String, dynamic> json) => MixerOutput(
    width: (json['width'] as num?)?.toInt() ?? 640,
    height: (json['height'] as num?)?.toInt() ?? 360,
    videoKbps: (json['videoKbps'] as num?)?.toInt() ?? 400,
    audioKbps: (json['audioKbps'] as num?)?.toInt() ?? 64,
    fps: (json['fps'] as num?)?.toInt() ?? 30,
  );

  final int width;
  final int height;
  final int videoKbps;
  final int audioKbps;
  final int fps;

  Map<String, dynamic> toCommand() => {
    'type': 'output',
    'width': width,
    'height': height,
    'videoKbps': videoKbps,
    'audioKbps': audioKbps,
    'fps': fps,
  };

  bool sameAs(MixerOutput other) =>
      width == other.width &&
      height == other.height &&
      videoKbps == other.videoKbps &&
      audioKbps == other.audioKbps &&
      fps == other.fps;
}

/// `off` | `connecting` | `live` | `reconnecting`.
class MixerLive {
  const MixerLive({
    required this.state,
    this.sinceMs = 0,
    this.kbps = 0,
    this.droppedFrames = 0,
  });

  factory MixerLive.fromJson(Map<String, dynamic> json) => MixerLive(
    state: (json['state'] as String?) ?? 'off',
    sinceMs: (json['sinceMs'] as num?)?.toInt() ?? 0,
    kbps: (json['kbps'] as num?)?.toInt() ?? 0,
    droppedFrames: (json['droppedFrames'] as num?)?.toInt() ?? 0,
  );

  final String state;
  final int sinceMs;
  final int kbps;
  final int droppedFrames;

  bool get isOff => state == 'off';
}

class MixerState {
  const MixerState({
    required this.cameras,
    required this.program,
    required this.preview,
    required this.fadeToBlack,
    required this.lowerThirdVisible,
    required this.lowerThirdTitle,
    required this.lowerThirdSubtitle,
    required this.lowerThirdColor,
    required this.logo,
    required this.title,
    required this.social,
    required this.ticker,
    required this.audioSource,
    required this.audioGainDb,
    required this.output,
    required this.live,
    this.cpuPct,
    this.encoder,
  });

  factory MixerState.fromJson(Map<String, dynamic> json) {
    final lowerThird = (json['lowerThird'] as Map?)?.cast<String, dynamic>() ?? const {};
    final audio = (json['audio'] as Map?)?.cast<String, dynamic>() ?? const {};
    final engine = (json['engine'] as Map?)?.cast<String, dynamic>() ?? const {};
    return MixerState(
      cameras: [
        for (final camera in (json['cameras'] as List?) ?? const [])
          MixerCamera.fromJson((camera as Map).cast<String, dynamic>()),
      ],
      program: json['program'] as String?,
      preview: json['preview'] as String?,
      fadeToBlack: (json['fadeToBlack'] as bool?) ?? false,
      lowerThirdVisible: (lowerThird['visible'] as bool?) ?? false,
      lowerThirdTitle: (lowerThird['title'] as String?) ?? '',
      lowerThirdSubtitle: (lowerThird['subtitle'] as String?) ?? '',
      lowerThirdColor: (lowerThird['color'] as String?) ?? '#FFFFFF',
      logo: MixerLogo.fromJson((json['logo'] as Map?)?.cast<String, dynamic>() ?? const {}),
      title: MixerTitle.fromJson((json['title'] as Map?)?.cast<String, dynamic>() ?? const {}),
      social: MixerSocial.fromJson((json['social'] as Map?)?.cast<String, dynamic>() ?? const {}),
      ticker: MixerTicker.fromJson((json['ticker'] as Map?)?.cast<String, dynamic>() ?? const {}),
      audioSource: (audio['source'] as String?) ?? 'program',
      audioGainDb: (audio['gainDb'] as num?)?.toDouble() ?? 0,
      output: MixerOutput.fromJson((json['output'] as Map?)?.cast<String, dynamic>() ?? const {}),
      live: MixerLive.fromJson((json['live'] as Map?)?.cast<String, dynamic>() ?? const {}),
      cpuPct: (engine['cpuPct'] as num?)?.toDouble(),
      encoder: engine['encoder'] as String?,
    );
  }

  final List<MixerCamera> cameras;
  final String? program;
  final String? preview;
  final bool fadeToBlack;
  final bool lowerThirdVisible;
  final String lowerThirdTitle;
  final String lowerThirdSubtitle;

  /// `#RRGGBB`.
  final String lowerThirdColor;
  final MixerLogo logo;
  final MixerTitle title;
  final MixerSocial social;
  final MixerTicker ticker;
  final String audioSource;
  final double audioGainDb;
  final MixerOutput output;
  final MixerLive live;
  final double? cpuPct;
  final String? encoder;
}

/// The logo drawn over the programme.
class MixerLogo {
  const MixerLogo({required this.visible, required this.path, required this.position, required this.size});

  factory MixerLogo.fromJson(Map<String, dynamic> json) => MixerLogo(
    visible: (json['visible'] as bool?) ?? false,
    path: (json['path'] as String?) ?? '',
    position: (json['position'] as String?) ?? 'topRight',
    size: (json['size'] as num?)?.toDouble() ?? 0.12,
  );

  final bool visible;

  /// Image file on this computer; empty until one is chosen.
  final String path;

  /// topLeft, topRight, bottomLeft or bottomRight.
  final String position;

  /// Share of the picture width.
  final double size;
}

/// A full-screen title card.
class MixerTitle {
  const MixerTitle({required this.visible, required this.title, required this.subtitle, required this.color});

  factory MixerTitle.fromJson(Map<String, dynamic> json) => MixerTitle(
    visible: (json['visible'] as bool?) ?? false,
    title: (json['title'] as String?) ?? '',
    subtitle: (json['subtitle'] as String?) ?? '',
    color: (json['color'] as String?) ?? '#FFFFFF',
  );

  final bool visible;
  final String title;
  final String subtitle;
  final String color;
}

/// Social handles shown on one line in a corner.
class MixerSocial {
  const MixerSocial({required this.visible, required this.handles, required this.position, required this.color});

  factory MixerSocial.fromJson(Map<String, dynamic> json) => MixerSocial(
    visible: (json['visible'] as bool?) ?? false,
    handles: [for (final h in (json['handles'] as List?) ?? const []) h as String],
    position: (json['position'] as String?) ?? 'bottomRight',
    color: (json['color'] as String?) ?? '#FFFFFF',
  );

  final bool visible;
  final List<String> handles;
  final String position;
  final String color;
}

/// Text scrolling along the top or bottom edge.
class MixerTicker {
  const MixerTicker({
    required this.visible,
    required this.text,
    required this.position,
    required this.speed,
    required this.color,
  });

  factory MixerTicker.fromJson(Map<String, dynamic> json) => MixerTicker(
    visible: (json['visible'] as bool?) ?? false,
    text: (json['text'] as String?) ?? '',
    position: (json['position'] as String?) ?? 'bottom',
    speed: (json['speed'] as num?)?.toInt() ?? 2,
    color: (json['color'] as String?) ?? '#FFFFFF',
  );

  final bool visible;
  final String text;

  /// top or bottom.
  final String position;

  /// 1 slow, 2 normal, 3 fast.
  final int speed;
  final String color;
}

/// A capture device on this PC, as listed by `listLocalDevices`.
class LocalCaptureDevice {
  const LocalCaptureDevice({required this.name, required this.id});

  final String name;

  /// The video device's path, or the audio device's id.
  final String id;
}

/// The PC's video and audio capture devices (USB cameras, capture cards,
/// microphones).
class LocalCaptureDevices {
  const LocalCaptureDevices({required this.video, required this.audio});

  factory LocalCaptureDevices.fromJson(Map<String, dynamic> json) {
    List<LocalCaptureDevice> read(String list, String idKey) => [
      for (final Object? item in (json[list] as List<Object?>?) ?? const [])
        if (item is Map && item[idKey] is String)
          LocalCaptureDevice(name: (item['name'] as String?) ?? 'Device', id: item[idKey] as String),
    ];
    return LocalCaptureDevices(video: read('video', 'path'), audio: read('audio', 'id'));
  }

  final List<LocalCaptureDevice> video;
  final List<LocalCaptureDevice> audio;
}

/// A device the engine just paired; [url] is shown as a QR code for the camera app.
class MixerPairing {
  const MixerPairing({required this.name, required this.token, required this.url});

  final String name;
  final String token;
  final String url;
}

enum MixerFrameKind { program, preview, camera }

/// One monitor image. Wire format (PROTOCOL §2): byte 0 = kind
/// (0 program, 1 preview, 2 camera tile), bytes 1–36 = deviceId as ASCII,
/// space-padded, then the JPEG.
class MixerFrame {
  const MixerFrame({required this.kind, required this.deviceId, required this.jpeg});

  static const int headerLength = 37;

  /// Null for a frame too short to carry a header, or of an unknown kind.
  static MixerFrame? decode(Uint8List bytes) {
    if (bytes.length <= headerLength) return null;
    final MixerFrameKind kind;
    switch (bytes[0]) {
      case 0:
        kind = MixerFrameKind.program;
      case 1:
        kind = MixerFrameKind.preview;
      case 2:
        kind = MixerFrameKind.camera;
      default:
        return null;
    }
    final String deviceId = ascii.decode(bytes.sublist(1, headerLength), allowInvalid: true).trim();
    return MixerFrame(kind: kind, deviceId: deviceId, jpeg: Uint8List.sublistView(bytes, headerLength));
  }

  /// Encodes a frame; used by tests that stand in for the engine.
  static Uint8List encode(MixerFrameKind kind, String deviceId, List<int> jpeg) {
    final builder = BytesBuilder(copy: false)
      ..addByte(kind.index)
      ..add(ascii.encode(deviceId.padRight(headerLength - 1).substring(0, headerLength - 1)))
      ..add(jpeg);
    return builder.takeBytes();
  }

  final MixerFrameKind kind;
  final String deviceId;
  final Uint8List jpeg;

  /// Key in the frame store: `program`, `preview`, or the camera's deviceId.
  String get key => switch (kind) {
    MixerFrameKind.program => 'program',
    MixerFrameKind.preview => 'preview',
    MixerFrameKind.camera => deviceId,
  };
}

/// Output presets offered to the operator.
class OutputPreset {
  const OutputPreset(this.label, this.output);

  final String label;
  final MixerOutput output;
}

const List<OutputPreset> outputPresets = [
  // The home uplink measured 70-200 kbit/s publicly; 280k is the lightest
  // that still looks clean for a mostly static scene (qsvh264enc, SSIM 0.976
  // on A12 footage).
  OutputPreset(
    'Home link 360p 280k',
    MixerOutput(width: 640, height: 360, videoKbps: 280, audioKbps: 64, fps: 30),
  ),
  OutputPreset(
    'Church network 360p 800k',
    MixerOutput(width: 640, height: 360, videoKbps: 800, audioKbps: 96, fps: 30),
  ),
  OutputPreset(
    'Church network 720p 2.5M',
    MixerOutput(width: 1280, height: 720, videoKbps: 2500, audioKbps: 128, fps: 30),
  ),
  OutputPreset(
    '1080p 4.5M',
    MixerOutput(width: 1920, height: 1080, videoKbps: 4500, audioKbps: 128, fps: 30),
  ),
];
