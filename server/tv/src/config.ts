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
};
