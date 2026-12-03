// Dart mirrors of the radio desk's control protocol (mixer/PROTOCOL.md §4):
// what `kingdom_mixer --mode radio` reports, and the pieces of its commands.

double _d(Object? v, [double fallback = 0]) => v is num ? v.toDouble() : fallback;
double? _dn(Object? v) => v is num ? v.toDouble() : null;

/// A Windows sound input (`listInputs`).
class DeskInput {
  const DeskInput({required this.id, required this.name, this.channels = 2, this.isVirtual = false});

  factory DeskInput.fromJson(Map<String, dynamic> json) => DeskInput(
    id: '${json['id']}',
    name: (json['name'] as String?) ?? 'Input',
    channels: (json['channels'] as num?)?.toInt() ?? 2,
    isVirtual: (json['virtual'] as bool?) ?? false,
  );

  final String id;
  final String name;
  final int channels;

  /// Carries no microphone (Steam, VB-Audio and the like).
  final bool isVirtual;
}

/// A Windows sound output, for the presenter's headphones (`listOutputs`).
class DeskOutput {
  const DeskOutput({required this.id, required this.name});

  factory DeskOutput.fromJson(Map<String, dynamic> json) =>
      DeskOutput(id: '${json['id']}', name: (json['name'] as String?) ?? 'Output');

  final String id;
  final String name;
}

/// Which channels of an input a strip takes. Channel numbers are 0-based
/// (the UI shows them from 1).
sealed class ChannelPickChoice {
  const ChannelPickChoice();

  /// Channels 1-2 (a mono input feeds both sides).
  const factory ChannelPickChoice.stereo() = StereoPick;

  /// One channel, centred: one mic on a mixer with separate outputs.
  const factory ChannelPickChoice.mono(int channel) = MonoPick;

  /// Two channels as left and right.
  const factory ChannelPickChoice.pair(int left, int right) = PairPick;

  factory ChannelPickChoice.fromJson(Object? json) {
    if (json is Map) {
      final Object? mono = json['mono'];
      if (mono is num) return ChannelPickChoice.mono(mono.toInt());
      final Object? pair = json['pair'];
      if (pair is List && pair.length == 2) {
        return ChannelPickChoice.pair((pair[0] as num).toInt(), (pair[1] as num).toInt());
      }
    }
    return const ChannelPickChoice.stereo();
  }

  Object toJson();
}

class StereoPick extends ChannelPickChoice {
  const StereoPick();
  @override
  Object toJson() => 'stereo';
}

class MonoPick extends ChannelPickChoice {
  const MonoPick(this.channel);
  final int channel;
  @override
  Object toJson() => {'mono': channel};
}

class PairPick extends ChannelPickChoice {
  const PairPick(this.left, this.right);
  final int left;
  final int right;
  @override
  Object toJson() => {
    'pair': [left, right],
  };
}

/// Starting points for a strip's processing.
enum DeskPreset {
  studioMic,
  laptopMic,
  mixerMainMix,
  music,
  custom
  ;

  static DeskPreset fromJson(Object? json) =>
      DeskPreset.values.where((p) => p.name == json).firstOrNull ?? DeskPreset.custom;
}

/// Everything adjustable on one strip.
class StripSettings {
  const StripSettings({
    this.preset = DeskPreset.studioMic,
    this.gainDb = 0,
    this.faderDb = 0,
    this.mute = false,
    this.highpass = true,
    this.denoise = true,
    this.gateDb,
    this.eq = const [0, 0, 0, 0],
    this.comp = 0.5,
    this.reverbSend = 0,
    this.echoSend = 0,
    this.duck = false,
  });

  factory StripSettings.fromJson(Map<String, dynamic> json) => StripSettings(
    preset: DeskPreset.fromJson(json['preset']),
    gainDb: _d(json['gainDb']),
    faderDb: _d(json['faderDb']),
    mute: (json['mute'] as bool?) ?? false,
    highpass: (json['highpass'] as bool?) ?? true,
    denoise: (json['denoise'] as bool?) ?? false,
    gateDb: _dn(json['gateDb']),
    eq: ((json['eq'] as List?) ?? const [0, 0, 0, 0]).map(_d).toList(),
    comp: _d(json['comp']),
    reverbSend: _d(json['reverbSend']),
    echoSend: _d(json['echoSend']),
    duck: (json['duck'] as bool?) ?? false,
  );

  final DeskPreset preset;
  final double gainDb;
  final double faderDb;
  final bool mute;

  /// Rumble filter (~80 Hz).
  final bool highpass;

  /// Noise removal.
  final bool denoise;

  /// Noise gate threshold; null when off.
  final double? gateDb;

  /// Low, mid, high and presence, in dB.
  final List<double> eq;

  /// Compressor amount, 0..1.
  final double comp;
  final double reverbSend;
  final double echoSend;

  /// Dips under a speaking voice (music beds).
  final bool duck;
}

/// A change to some of a strip's settings (`setStrip`). Only the fields given
/// are sent; a `preset` resets the processing to it first.
class StripSettingsPatch {
  const StripSettingsPatch({
    this.preset,
    this.gainDb,
    this.faderDb,
    this.mute,
    this.highpass,
    this.denoise,
    this.gateDb,
    this.gateOff = false,
    this.eq,
    this.comp,
    this.reverbSend,
    this.echoSend,
    this.duck,
  });

  final DeskPreset? preset;
  final double? gainDb;
  final double? faderDb;
  final bool? mute;
  final bool? highpass;
  final bool? denoise;
  final double? gateDb;

  /// Turns the gate off (sends `gateDb: null`).
  final bool gateOff;
  final List<double>? eq;
  final double? comp;
  final double? reverbSend;
  final double? echoSend;
  final bool? duck;

  Map<String, dynamic> toJson() => {
    if (preset != null) 'preset': preset!.name,
    if (gainDb != null) 'gainDb': gainDb,
    if (faderDb != null) 'faderDb': faderDb,
    if (mute != null) 'mute': mute,
    if (highpass != null) 'highpass': highpass,
    if (denoise != null) 'denoise': denoise,
    if (gateOff) 'gateDb': null else if (gateDb != null) 'gateDb': gateDb,
    if (eq != null) 'eq': eq,
    if (comp != null) 'comp': comp,
    if (reverbSend != null) 'reverbSend': reverbSend,
    if (echoSend != null) 'echoSend': echoSend,
    if (duck != null) 'duck': duck,
  };
}

/// A player strip's file.
class DeskPlayer {
  const DeskPlayer({
    this.title = '',
    this.positionS = 0,
    this.durationS,
    this.playing = false,
    this.loop = false,
    this.error,
  });

  factory DeskPlayer.fromJson(Map<String, dynamic> json) => DeskPlayer(
    title: (json['title'] as String?) ?? '',
    positionS: _d(json['positionS']),
    durationS: _dn(json['durationS']),
    playing: (json['playing'] as bool?) ?? false,
    loop: (json['loop'] as bool?) ?? false,
    error: json['error'] as String?,
  );

  final String title;
  final double positionS;

  /// Null when the file doesn't say (some MP3s).
  final double? durationS;
  final bool playing;
  final bool loop;
  final String? error;
}

enum DeskStripStatus { ok, disconnected }

class DeskStrip {
  const DeskStrip({
    required this.id,
    required this.name,
    this.deviceId,
    this.channels = const ChannelPickChoice.stereo(),
    this.settings = const StripSettings(),
    this.status = DeskStripStatus.ok,
    this.error,
    this.player,
  });

  factory DeskStrip.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> source = ((json['source'] as Map?) ?? const {}).cast<String, dynamic>();
    final Object? player = json['player'];
    return DeskStrip(
      id: '${json['id']}',
      name: (json['name'] as String?) ?? '',
      deviceId: source['kind'] == 'device' ? source['deviceId'] as String? : null,
      channels: ChannelPickChoice.fromJson(source['channels']),
      settings: StripSettings.fromJson(((json['settings'] as Map?) ?? const {}).cast<String, dynamic>()),
      status: json['status'] == 'ok' ? DeskStripStatus.ok : DeskStripStatus.disconnected,
      error: json['error'] as String?,
      player: player is Map ? DeskPlayer.fromJson(player.cast<String, dynamic>()) : null,
    );
  }

  /// The strip jingles play through (engine id `cart`).
  static const String cartId = 'cart';

  final String id;
  final String name;

  /// The input it captures; null for a player.
  final String? deviceId;
  final ChannelPickChoice channels;
  final StripSettings settings;
  final DeskStripStatus status;
  final String? error;

  /// Set on player strips.
  final DeskPlayer? player;

  bool get isPlayer => deviceId == null;
  bool get isCart => id == cartId;
}

/// Master fader and the shared effects.
class DeskMaster {
  const DeskMaster({this.db = 0, this.reverb = 0.5, this.echoMs = 300});

  final double db;

  /// Reverb room size, 0..1.
  final double reverb;
  final int echoMs;
}

enum DeskMonitorStatus { off, ok, error }

class DeskMonitor {
  const DeskMonitor({this.deviceId, this.status = DeskMonitorStatus.off, this.error});

  final String? deviceId;
  final DeskMonitorStatus status;
  final String? error;
}

enum DeskLiveStatus {
  off,
  connecting,
  live,
  reconnecting
  ;

  static DeskLiveStatus fromJson(Object? json) =>
      DeskLiveStatus.values.where((s) => s.name == json).firstOrNull ?? DeskLiveStatus.off;
}

class DeskLive {
  const DeskLive({this.status = DeskLiveStatus.off, this.error});

  final DeskLiveStatus status;
  final String? error;
}

/// The engine's `state` event.
class DeskSnapshot {
  const DeskSnapshot({
    this.strips = const [],
    this.master = const DeskMaster(),
    this.monitor = const DeskMonitor(),
    this.live = const DeskLive(),
  });

  factory DeskSnapshot.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> master = ((json['master'] as Map?) ?? const {}).cast<String, dynamic>();
    final Map<String, dynamic> effects = ((json['effects'] as Map?) ?? const {}).cast<String, dynamic>();
    final Map<String, dynamic> monitor = ((json['monitor'] as Map?) ?? const {}).cast<String, dynamic>();
    return DeskSnapshot(
      strips: ((json['strips'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(DeskStrip.fromJson)
          .toList(),
      master: DeskMaster(
        db: _d(master['db']),
        reverb: _d(effects['reverb'], 0.5),
        echoMs: (effects['echoMs'] as num?)?.toInt() ?? 300,
      ),
      monitor: DeskMonitor(
        deviceId: monitor['deviceId'] as String?,
        status: DeskMonitorStatus.values.where((s) => s.name == monitor['status']).firstOrNull ?? DeskMonitorStatus.off,
        error: monitor['error'] as String?,
      ),
      live: DeskLive(status: DeskLiveStatus.fromJson(json['live']), error: json['liveError'] as String?),
    );
  }

  final List<DeskStrip> strips;
  final DeskMaster master;
  final DeskMonitor monitor;
  final DeskLive live;
}

class StripMeter {
  const StripMeter({
    this.rmsDb = -100,
    this.peakDb = -100,
    this.gateDb = 0,
    this.grDb = 0,
    this.duckDb = 0,
    this.positionS,
  });

  factory StripMeter.fromJson(Map<String, dynamic> json) => StripMeter(
    rmsDb: _d(json['rmsDb'], -100),
    peakDb: _d(json['peakDb'], -100),
    gateDb: _d(json['gateDb']),
    grDb: _d(json['grDb']),
    duckDb: _d(json['duckDb']),
    positionS: _dn(json['positionS']),
  );

  final double rmsDb;
  final double peakDb;

  /// How far the gate is holding the strip down.
  final double gateDb;

  /// Compressor gain reduction.
  final double grDb;
  final double duckDb;

  /// A player's position.
  final double? positionS;
}

/// The engine's `meters` event, about 10 a second.
class DeskMeters {
  const DeskMeters({this.strips = const {}, this.masterRmsDb, this.masterPeakDb, this.limiterGrDb = 0});

  factory DeskMeters.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> master = ((json['master'] as Map?) ?? const {}).cast<String, dynamic>();
    final Map<String, dynamic> strips = ((json['strips'] as Map?) ?? const {}).cast<String, dynamic>();
    return DeskMeters(
      strips: {
        for (final MapEntry<String, dynamic> e in strips.entries)
          if (e.value is Map<String, dynamic>) e.key: StripMeter.fromJson(e.value as Map<String, dynamic>),
      },
      masterRmsDb: _dn(master['rmsDb']),
      masterPeakDb: _dn(master['peakDb']),
      limiterGrDb: _d(master['limiterGrDb']),
    );
  }

  final Map<String, StripMeter> strips;
  final double? masterRmsDb;
  final double? masterPeakDb;
  final double limiterGrDb;
}
