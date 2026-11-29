import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pairing.dart';

/// The operator's view while the phone sits on a tripod: the camera picture fills
/// the screen, and a red or green border says whether it's live or next.
class CameraScreen extends StatefulWidget {
  const CameraScreen({required this.settings, required this.onRepair, super.key});

  final CameraSettings settings;
  final VoidCallback onRepair;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  static const _control = MethodChannel('awaken_camera/control');
  static const _status = EventChannel('awaken_camera/status');

  int? _textureId;
  Map<dynamic, dynamic> _info = const {};
  StreamSubscription<dynamic>? _sub;
  String? _startError;

  bool get _streaming => _info['streaming'] == true;

  @override
  void initState() {
    super.initState();
    _control.invokeMethod<int>('init').then((id) {
      if (mounted) setState(() => _textureId = id);
    });
    _sub = _status.receiveBroadcastStream().listen((event) {
      if (mounted) setState(() => _info = event as Map<dynamic, dynamic>);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _toggle() async {
    setState(() => _startError = null);
    try {
      if (_streaming) {
        await _control.invokeMethod('stop');
      } else {
        await _control.invokeMethod('start', {
          'url': widget.settings.pairedUrl,
          'deviceId': widget.settings.deviceId,
          'name': widget.settings.name,
        });
      }
    } on PlatformException catch (e) {
      setState(() => _startError = e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String tally = _streaming ? (_info['tally'] as String? ?? 'off') : 'off';
    final Color? tallyColor = switch (tally) {
      'program' => Colors.red,
      'preview' => Colors.green,
      _ => null,
    };
    final String? error = _startError ?? _info['error'] as String?;
    final bool unauthorized = _info['state'] == 'unauthorized';

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          border: Border.all(color: tallyColor ?? Colors.transparent, width: 14),
        ),
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: _textureId == null ? const SizedBox() : Texture(textureId: _textureId!),
              ),
            ),
            if (tallyColor != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ColoredBox(
                  color: tallyColor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      tally == 'program' ? 'ON AIR' : 'PREVIEW',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 4),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 12,
              bottom: 12,
              child: _StatusPanel(info: _info, name: widget.settings.name, streaming: _streaming),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!_streaming)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: IconButton.filledTonal(
                        tooltip: 'Rename or pair again',
                        onPressed: widget.onRepair,
                        icon: const Icon(Icons.settings),
                      ),
                    ),
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: FilledButton(
                      onPressed: _textureId == null ? null : _toggle,
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        backgroundColor: _streaming ? Colors.white : Colors.red,
                        foregroundColor: _streaming ? Colors.black : Colors.white,
                      ),
                      child: Text(_streaming ? 'STOP' : 'START', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
            if (_info['thermalLocked'] == true && _streaming)
              const _Banner(
                color: Colors.orange,
                text: 'The phone is hot, so it is sending lower quality. Move it out of the sun or its case.',
              ),
            if (error != null && !(_streaming && _info['connected'] == true))
              _Banner(
                color: unauthorized ? Colors.red : Colors.blueGrey,
                text: error,
                action: unauthorized ? ('Pair again', widget.onRepair) : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({required this.info, required this.name, required this.streaming});

  final Map<dynamic, dynamic> info;
  final String name;
  final bool streaming;

  @override
  Widget build(BuildContext context) {
    final num? temp = info['tempC'] as num?;
    final List<String> lines = [
      name,
      streaming ? _connection(info['connection'] as String? ?? '') : 'Not streaming',
      if (streaming) '${(info['tier'] as String? ?? '-').toUpperCase()} ${info['width'] ?? ''}x${info['height'] ?? ''} · ${info['kbps'] ?? 0} kbit/s',
      'Battery ${info['batteryPct'] ?? '-'}% · ${temp == null ? '-' : temp.toStringAsFixed(1)}°C',
    ];
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in lines)
              Text(line, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  String _connection(String state) => switch (state) {
        'connected' => 'Connected to mixer',
        'connecting' => 'Connecting…',
        '' => 'Starting…',
        _ => state[0].toUpperCase() + state.substring(1),
      };
}

class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.text, this.action});

  final Color color;
  final String text;
  final (String, VoidCallback)? action;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60,
      left: 24,
      right: 180,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15))),
              if (action != null)
                TextButton(
                  onPressed: action!.$2,
                  child: Text(action!.$1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
