function required(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

export const config = {
  rtmpPort: Number(process.env.RADIO_RTMP_PORT ?? 1937),
  httpPort: Number(process.env.RADIO_HTTP_PORT ?? 8002),
  statusPort: Number(process.env.RADIO_STATUS_PORT ?? 8003),
  databaseUrl: required('DATABASE_URL'),
  mediaStorageDir: required('MEDIA_STORAGE_DIR'),
  ffmpegPath: process.env.FFMPEG_PATH ?? 'ffmpeg',
  // Full icecast:// URL, source credentials and mount point included
  // (e.g. icecast://source:hackme@host:8000/radio.mp3). Left unset, the
  // live/playlist switching still runs — only the final Icecast push is
  // skipped, useful for testing the orchestration alone.
  icecastUrl: process.env.ICECAST_URL,
};
