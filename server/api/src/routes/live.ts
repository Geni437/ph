import { createHash } from 'node:crypto';
import type { FastifyInstance } from 'fastify';
import { rejectUnlessAuthorized } from '../auth.js';
import { config } from '../config.js';

const STREAM_KEY_RE = /^[a-z0-9_-]{1,32}$/;
// The relay checks a signature only at connect, so it only has to outlive
// the handshake; the mixer asks for a fresh one on every reconnect.
const TTL_SECONDS = 120;

export async function liveRoutes(app: FastifyInstance) {
  // Signs a publish URL for the live production mixer. The secret stays on
  // the server: the admin app (already holding the API token) asks for each
  // signature instead of carrying RTMP_PUBLISH_SECRET itself.
  app.post<{ Body: { streamKey?: string } }>('/api/live/publish-url', async (request, reply) => {
    if (rejectUnlessAuthorized(request, reply)) return;
    if (!config.liveRtmpBase || !config.liveHlsBase) {
      return reply.code(503).send({ error: 'Live publishing is not configured on this server.' });
    }
    const streamKey = request.body?.streamKey ?? 'main';
    if (typeof streamKey !== 'string' || !STREAM_KEY_RE.test(streamKey)) {
      return reply.code(400).send({ error: 'streamKey must be 1-32 of a-z, 0-9, _ or -' });
    }
    const path = `/live/${streamKey}`;
    let query = '';
    if (config.rtmpPublishSecret) {
      const exp = Math.floor(Date.now() / 1000) + TTL_SECONDS;
      const sign = createHash('md5').update(`${path}-${exp}-${config.rtmpPublishSecret}`).digest('hex');
      query = `?sign=${exp}-${sign}`;
    }
    // Same signature, for publishing over a WebSocket through this API's own
    // public host when the mixer can't reach the relay's RTMP port (another
    // network). Only offered when publishes are signed.
    const host = request.headers['x-forwarded-host'] ?? request.headers.host;
    // Behind the Cloudflare Tunnel the request arrives as plain http but the
    // client used https; only a direct local request gets ws://.
    const forwardedProto = String(request.headers['x-forwarded-proto'] ?? '');
    const viaHttps = forwardedProto.includes('https') || String(request.headers['cf-visitor'] ?? '').includes('https');
    const proto = viaHttps || request.protocol === 'https' ? 'wss' : 'ws';
    const wsUrl = config.rtmpPublishSecret && typeof host === 'string'
      ? `${proto}://${host}/api/live/ingest/${streamKey}${query}`
      : null;
    return {
      rtmpUrl: `${config.liveRtmpBase}${path}${query}`,
      wsUrl,
      hlsUrl: `${config.liveHlsBase}/hls${path}/index.m3u8`,
    };
  });
}
