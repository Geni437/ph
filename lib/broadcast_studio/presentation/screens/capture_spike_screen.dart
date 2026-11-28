import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

/// Phase 2 spike (see the broadcasting plan): the first unverified link in
/// the Broadcast Studio pipeline is "can this app even capture a live
/// camera feed on Windows at all." Nothing here composites, encodes, or
/// pushes RTMP yet — those are the next steps, gated on this one working.
class CaptureSpikeScreen extends StatefulWidget {
  const CaptureSpikeScreen({super.key});

  @override
  State<CaptureSpikeScreen> createState() => _CaptureSpikeScreenState();
}

class _CaptureSpikeScreenState extends State<CaptureSpikeScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cameras = await availableCameras();
      setState(() => _cameras = cameras);
      if (cameras.isEmpty) {
        setState(() => _errorText = 'No camera found.');
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } on Object catch (error) {
      if (mounted) setState(() => _errorText = error.toString());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Broadcast Studio — capture spike')),
      body: Center(
        child: _errorText != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              )
            : _controller == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Found ${_cameras.length} camera(s): ${_cameras.map((c) => c.name).join(', ')}'),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 640,
                    height: 480,
                    child: CameraPreview(_controller!),
                  ),
                ],
              ),
      ),
    );
  }
}
