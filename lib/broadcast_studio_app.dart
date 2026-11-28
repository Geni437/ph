import 'package:flutter/material.dart';

import 'broadcast_studio/presentation/screens/capture_spike_screen.dart';

/// A third, Windows-only app — the operator-facing "Broadcast Studio"
/// custom mixer (see the broadcasting plan's Phase 2). Separate from
/// `KingdomPlatformApp`/`AdminApp` the same way those two are separate from
/// each other: its own entry point (`lib/main_broadcast_studio.dart`), no
/// shared router/shell, since this isn't a content-admin screen — it's a
/// live-production tool an operator runs full-screen during a service.
class BroadcastStudioApp extends StatelessWidget {
  const BroadcastStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Broadcast Studio',
      debugShowCheckedModeBanner: false,
      home: CaptureSpikeScreen(),
    );
  }
}
