function required(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

export const config = {
  databaseUrl: required('DATABASE_URL'),
  // Same storage root as server/api: media_items.file_path is relative to it.
  mediaStorageDir: required('MEDIA_STORAGE_DIR'),
  ffmpegPath: process.env.FFMPEG_PATH ?? 'ffmpeg',
  ffprobePath: process.env.FFPROBE_PATH ?? 'ffprobe',
  // media-relay's RTMP listener. The station publishes under the `radio` app,
  // which media-relay keeps HLS-only (never restreamed to Facebook/YouTube).
  relayRtmpBase: process.env.RADIO_RELAY_RTMP_URL ?? 'rtmp://127.0.0.1:1935',
  // media-relay's HTTP-FLV port: where live sources are read from and checked.
  relayHttpBase: process.env.RADIO_RELAY_HTTP_URL ?? 'http://127.0.0.1:8000',
  streamPath: '/radio/channel',
  // A presenter's microphone, published from the admin app (through the API's
  // WebSocket ingest when off the LAN) as stream key `radio`.
  micPath: '/live/radio',
  // The admin app's sound desk: already cleaned, mixed and limited on the
  // presenter's PC, so it airs without the leveller.
  deskPath: '/live/radiodesk',
  // The Broadcast Studio's programme, carried when "Same as the Studio" is on.
  studioPath: process.env.RADIO_STUDIO_PATH ?? '/live/main',
  // Must equal media-relay's RTMP_PUBLISH_SECRET when that is set.
  rtmpPublishSecret: process.env.RTMP_PUBLISH_SECRET,
  // IANA zone the schedule's start times are written in. Unset = the
  // database's own TimeZone setting.
  timezone: process.env.RADIO_TIMEZONE || null,
  statusPort: Number(process.env.RADIO_STATUS_PORT ?? 8003),
  // Speech and music both sound fine at 96k AAC stereo, and it stays far
  // below the server's uplink even with many listeners per Cloudflare edge.
  audioKbps: Number(process.env.RADIO_AUDIO_KBPS ?? 96),
};
