import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'camera_screen.dart';
import 'pairing.dart';
import 'pairing_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The phone sits sideways on a tripod and the camera encodes landscape, so the
  // whole app stays landscape (including while streaming).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final CameraSettings settings = await CameraSettings.load();
  runApp(AwakenCameraApp(settings: settings));
}

class AwakenCameraApp extends StatefulWidget {
  const AwakenCameraApp({required this.settings, super.key});

  final CameraSettings settings;

  @override
  State<AwakenCameraApp> createState() => _AwakenCameraAppState();
}

class _AwakenCameraAppState extends State<AwakenCameraApp> {
  late bool _pairing = widget.settings.pairedUrl == null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Awaken Camera',
      theme: ThemeData.dark(useMaterial3: true),
      home: _pairing
          ? PairingScreen(settings: widget.settings, onPaired: () => setState(() => _pairing = false))
          : CameraScreen(settings: widget.settings, onRepair: () => setState(() => _pairing = true)),
    );
  }
}
