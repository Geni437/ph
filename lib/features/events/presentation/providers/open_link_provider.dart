import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link outside the app (maps for "Get directions"). A provider so
/// tests can record the link instead of launching it.
final Provider<Future<bool> Function(Uri)> openLinkProvider = Provider(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
