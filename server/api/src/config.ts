import { mkdirSync } from 'node:fs';
import { join } from 'node:path';

function required(name: string): string {
  const value = process.env[name];
  if (!value) throw new Error(`Missing required env var: ${name}`);
  return value;
}

export const config = {
  port: Number(process.env.PORT ?? 3000),
  databaseUrl: required('DATABASE_URL'),
  mediaStorageDir: process.env.MEDIA_STORAGE_DIR ?? join(process.cwd(), 'data', 'media'),
  // Found urgent on real deployment: once this API is reachable from the
  // public internet (e.g. behind a Cloudflare Tunnel hostname), it had no
  // auth at all on write routes and no upload size limit — anyone who
  // found the hostname could create media_items rows, fill the disk via
  // tus, or upload a radio_track that would then play on the church's
  // live radio. Left unset, behavior is unchanged (no auth) so local/dev
  // testing needs no setup — **must be set before this is reachable beyond
  // localhost or a trusted LAN**. Read-only routes (GET /api/media, GET
  // /files/*) stay unauthenticated on purpose — the Members App reads them
  // directly and embedding a secret in a distributed app doesn't protect
  // anything anyway.
  apiAuthToken: process.env.API_AUTH_TOKEN,
  // Awaken Reach phones' own key for /api/reach/* (registrations, church
  // texts, opt-outs). Unset: those routes answer 503.
  reachApiToken: process.env.REACH_API_TOKEN,
  // The TV service's status port, which works out the playlist plan.
  tvStatusUrl: process.env.TV_STATUS_URL ?? 'http://127.0.0.1:8004',
  maxUploadBytes: Number(process.env.MAX_UPLOAD_BYTES ?? 5 * 1024 * 1024 * 1024), // 5GB
  // Uploaded videos are re-encoded to a low-bitrate HLS ladder (transcode.ts).
  ffmpegPath: process.env.FFMPEG_PATH ?? 'ffmpeg',
  ffprobePath: process.env.FFPROBE_PATH ?? 'ffprobe',
  // Live production (POST /api/live/publish-url). LIVE_RTMP_BASE is the relay's
  // RTMP address as the mixer laptop reaches it (e.g. rtmp://192.168.178.72:1935);
  // LIVE_HLS_BASE the public HLS host (e.g. https://media-live.<domain>).
  // RTMP_PUBLISH_SECRET must equal media-relay's.
  liveRtmpBase: process.env.LIVE_RTMP_BASE,
  liveHlsBase: process.env.LIVE_HLS_BASE,
  rtmpPublishSecret: process.env.RTMP_PUBLISH_SECRET,
  // Remote live ingest (wss://<api host>/api/live/ingest/<key>) republishes to
  // the relay on this same box. Defaults to the local RTMP port.
  liveRtmpLocal: process.env.LIVE_RTMP_LOCAL ?? 'rtmp://127.0.0.1:1935',
  // Awaken Prayer Watch: members sign in with Supabase; the API verifies their
  // access tokens (JWKS, else a cached /auth/v1/user check) and reads slots
  // through Supabase REST with the member's own token.
  supabaseUrl: process.env.SUPABASE_URL?.replace(/\/$/, ''),
  supabaseAnonKey: process.env.SUPABASE_ANON_KEY,
  // Test mode only: accept HS256 tokens signed with this secret.
  pwTestJwtSecret: process.env.NODE_ENV === 'test' ? process.env.PW_TEST_JWT_SECRET : undefined,
};

// start-api.bat ships with the placeholder uncommented so a copied-unedited
// config fails loudly here instead of running with a guessable token.
if (config.apiAuthToken === 'CHANGE_ME') {
  throw new Error('API_AUTH_TOKEN is still the placeholder "CHANGE_ME" -- set a real random value (see server/README.md "API authentication").');
}

// tus (resumable uploads) and the final media store both live under the same
// root, in separate subfolders — tus owns `uploads/` for in-progress files,
// finished uploads get moved into `files/` once a media_items row exists.
export const uploadsDir = join(config.mediaStorageDir, 'uploads');
export const filesDir = join(config.mediaStorageDir, 'files');

mkdirSync(uploadsDir, { recursive: true });
mkdirSync(filesDir, { recursive: true });
