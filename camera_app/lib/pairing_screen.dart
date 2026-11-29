import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'pairing.dart';

/// Pair this phone with the Studio: scan its QR code (or type the address), and
/// give the camera a name the producer will see.
class PairingScreen extends StatefulWidget {
  const PairingScreen({required this.settings, required this.onPaired, super.key});

  final CameraSettings settings;
  final VoidCallback onPaired;

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  late final TextEditingController _url = TextEditingController(text: widget.settings.pairedUrl ?? '');
  late final TextEditingController _name = TextEditingController(text: widget.settings.name);
  bool _scanning = false;
  String? _error;

  @override
  void dispose() {
    _url.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String? error = validatePairingUrl(_url.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    await widget.settings.savePairing(_url.text, _name.text);
    widget.onPaired();
  }

  void _onScan(BarcodeCapture capture) {
    for (final Barcode code in capture.barcodes) {
      final String? value = code.rawValue;
      if (value == null) continue;
      if (validatePairingUrl(value) == null) {
        setState(() {
          _url.text = value;
          _scanning = false;
          _error = null;
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pair with the Studio')),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _scanning
                  ? Stack(
                      children: [
                        MobileScanner(onDetect: _onScan),
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: FilledButton.tonal(
                            onPressed: () => setState(() => _scanning = false),
                            child: const Text('Cancel scan'),
                          ),
                        ),
                      ],
                    )
                  : Center(
                      // Scrollable so the landscape keyboard can't overflow it.
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'In the admin app, open Studio and choose "Add camera". '
                              'Then scan the QR code it shows.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: () => setState(() => _scanning = true),
                              icon: const Icon(Icons.qr_code_scanner),
                              label: const Text('Scan QR code'),
                              style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            SizedBox(
              width: 340,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Camera name',
                      helperText: 'Shown to the producer, e.g. "Pulpit" or "Wide"',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _url,
                    decoration: const InputDecoration(
                      labelText: 'Mixer address',
                      helperText: 'Filled in by the QR code, or type it in',
                    ),
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
