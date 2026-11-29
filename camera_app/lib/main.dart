import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const AwakenCameraApp());

class AwakenCameraApp extends StatelessWidget {
  const AwakenCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Awaken Camera',
      theme: ThemeData.dark(useMaterial3: true),
      home: const CameraScreen(),
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  static const _control = MethodChannel('awaken_camera/control');
  static const _status = EventChannel('awaken_camera/status');

  final _url = TextEditingController(text: 'ws://127.0.0.1:9000');
  int? _textureId;
  bool _streaming = false;
  Map<dynamic, dynamic> _info = const {};
  String _state = 'idle';

  @override
  void initState() {
    super.initState();
    _control.invokeMethod<int>('init').then((id) => setState(() => _textureId = id));
    _status.receiveBroadcastStream().listen((event) {
      final info = event as Map<dynamic, dynamic>;
      setState(() {
        _info = info;
        if (info['state'] != null) _state = info['state'] as String;
      });
    });
  }

  Future<void> _toggle() async {
    try {
      if (_streaming) {
        await _control.invokeMethod('stop');
      } else {
        await _control.invokeMethod('start', {'url': _url.text.trim()});
      }
      setState(() => _streaming = !_streaming);
    } on PlatformException catch (e) {
      setState(() => _state = e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String tally = (_info['tally'] as String?) ?? 'off';
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Center(
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: _textureId == null
                          ? const ColoredBox(color: Colors.black)
                          : Texture(textureId: _textureId!),
                    ),
                  ),
                  if (tally != 'off')
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: tally == 'program' ? Colors.red : Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          tally == 'program' ? 'ON AIR' : 'PREVIEW',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              width: 260,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _url,
                      enabled: !_streaming,
                      decoration: const InputDecoration(labelText: 'Mixer address'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _textureId == null ? null : _toggle,
                      child: Text(_streaming ? 'Stop' : 'Start'),
                    ),
                    const SizedBox(height: 16),
                    Text('State: $_state'),
                    Text('Tier: ${_info['tier'] ?? '-'} (${_info['width'] ?? '-'}x${_info['height'] ?? '-'})'),
                    Text('Sending: ${_info['kbps'] ?? 0} kbit/s'),
                    Text('Send queue: ${_info['queueBytes'] ?? 0} bytes'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
