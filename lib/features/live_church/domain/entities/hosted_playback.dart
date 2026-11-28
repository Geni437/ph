/// What to actually play for a sermon's self-hosted video: the server's
/// compressed HLS version when it exists, else the original upload.
class HostedPlayback {
  const HostedPlayback({required this.url, this.preparing = false});

  final String url;

  /// The server is still compressing this upload. The original is usually
  /// far too large for the church's uplink to stream, so don't try it.
  final bool preparing;
}
