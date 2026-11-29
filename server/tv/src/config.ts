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
  // media-relay's RTMP listener. The channel publishes under the `tv` app,
  // which media-relay keeps HLS-only (never restreamed to Facebook/YouTube).
  relayRtmpBase: process.env.TV_RELAY_RTMP_URL ?? 'rtmp://127.0.0.1:1935',
  streamPath: '/tv/channel',
  // Must equal media-relay's RTMP_PUBLISH_SECRET when that is set.
  rtmpPublishSecret: process.env.RTMP_PUBLISH_SECRET,
  // IANA zone the schedule's start times are written in (e.g. Africa/Johannesburg).
  // Unset = the database's own TimeZone setting.
  timezone: process.env.TV_TIMEZONE || null,
  // Shown when nothing is scheduled and there is no filler, and as the picture
  // for audio-only programmes. Unset = plain black.
  slateImage: process.env.TV_SLATE_IMAGE,
  statusPort: Number(process.env.TV_STATUS_PORT ?? 8004),
  // The channel crosses the server's uplink (~0.65 Mbit/s on the temporary home link) once per
  // Cloudflare edge, so the defaults stay well under it. Raise them only on
  // a connection with real upload capacity.
  width: Number(process.env.TV_WIDTH ?? 640),
  height: Number(process.env.TV_HEIGHT ?? 360),
  videoKbps: Number(process.env.TV_VIDEO_KBPS ?? 350),
  audioKbps: Number(process.env.TV_AUDIO_KBPS ?? 64),
};
