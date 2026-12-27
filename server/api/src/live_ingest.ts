// Remote live ingest: the mixer publishes its programme over a WebSocket
// (wss://<api host>/api/live/ingest/<key>?sign=<exp>-<md5>) when it can't reach
// the relay's RTMP port directly, e.g. from another network. The Cloudflare
// Tunnel carries WebSockets but not plain RTMP, and the box sits behind CGNAT.
//
// The socket carries the mixer's FLV byte stream unchanged. Each connection is
// piped into an FFmpeg stream copy that publishes to the relay on this box
// (signed like any other publish), so HLS, restream and cleanup stay the relay's.
import { spawn, type ChildProcess } from 'node:child_process';
import { createHash, timingSafeEqual } from 'node:crypto';
import type { IncomingMessage, Server } from 'node:http';
import type { Duplex } from 'node:stream';
import { WebSocketServer, createWebSocketStream, type WebSocket } from 'ws';
import { config } from './config.js';

const PATH_RE = /^\/api\/live\/ingest\/([a-z0-9_-]{1,32})$/;
// More than this many unsent bytes means the relay side has stalled; cut the
// connection so the mixer reconnects rather than buffering without limit.
const MAX_BACKLOG_BYTES = 8 * 1024 * 1024;

export function signPublish(path: string, ttlSeconds: number): string {
  const exp = Math.floor(Date.now() / 1000) + ttlSeconds;
  const sign = createHash('md5').update(`${path}-${exp}-${config.rtmpPublishSecret}`).digest('hex');
  return `${exp}-${sign}`;
}

/** Same check the relay applies to an RTMP publish: md5("<path>-<exp>-<secret>"), not expired. */
export function verifyPublish(path: string, signParam: string | null): boolean {
  if (!config.rtmpPublishSecret || !signParam) return false;
  const m = /^(\d+)-([0-9a-f]{32})$/.exec(signParam);
  if (!m) return false;
  if (Number(m[1]) < Math.floor(Date.now() / 1000)) return false;
  const expected = createHash('md5').update(`${path}-${m[1]}-${config.rtmpPublishSecret}`).digest('hex');
  return timingSafeEqual(Buffer.from(m[2]), Buffer.from(expected));
}

function refuse(socket: Duplex, status: number, text: string) {
  socket.end(`HTTP/1.1 ${status} ${text}\r\nConnection: close\r\nContent-Length: 0\r\n\r\n`);
  setTimeout(() => socket.destroy(), 1000).unref();
}

/**
 * Only the newest connection per stream key publishes; an older one is closed.
 * `gone` resolves once that connection has fully let go of the relay (its
 * FFmpeg exited, or it gave up before spawning one), so a replacement can wait
 * for it. Waiting on the previous entry's `gone` chains A -> B -> C correctly.
 */
type Entry = { ws: WebSocket; ffmpeg: ChildProcess | null; gone: Promise<void> };
const active = new Map<string, Entry>();

export function attachLiveIngest(server: Server, log: { info: (o: object, m: string) => void; warn: (o: object, m: string) => void }) {
  const wss = new WebSocketServer({ noServer: true, maxPayload: 4 * 1024 * 1024 });

  server.on('upgrade', (req: IncomingMessage, socket: Duplex, head: Buffer) => {
    const url = new URL(req.url ?? '/', 'http://x');
    // Prayer Watch sockets are answered by pw/live.ts on the same server.
    if (url.pathname.startsWith('/api/pw/')) return;
    const match = PATH_RE.exec(url.pathname);
    if (!match) {
      // Nothing else in this API accepts upgrades; don't leave the socket hanging.
      refuse(socket, 404, 'Not Found');
      return;
    }
    // A client resetting the connection must never crash the API: an
    // unhandled socket 'error' is fatal in Node.
    socket.on('error', () => socket.destroy());
    if (!config.rtmpPublishSecret || !config.liveRtmpLocal) {
      refuse(socket, 503, 'Service Unavailable');
      return;
    }
    const key = match[1];
    if (!verifyPublish(`/live/${key}`, url.searchParams.get('sign'))) {
      log.warn({ key }, 'live ingest refused: bad or expired signature');
      refuse(socket, 401, 'Unauthorized');
      return;
    }
    wss.handleUpgrade(req, socket, head, (ws) => void startIngest(ws, key, log));
  });
}

async function startIngest(ws: WebSocket, key: string, log: { info: (o: object, m: string) => void; warn: (o: object, m: string) => void }) {
  ws.on('error', () => {}); // Also surfaces as 'close'; must not be unhandled.
  // Created at once so frames that arrive while we wait (the FLV header and
  // codec configs come first) are held, with back-pressure, not dropped.
  const stream = createWebSocketStream(ws);
  stream.on('error', () => {});

  let markGone!: () => void;
  const entry: Entry = { ws, ffmpeg: null, gone: new Promise<void>((r) => (markGone = r)) };
  const previous = active.get(key);
  active.set(key, entry);
  if (previous) {
    // The relay refuses a second publisher on the same key, so the old one
    // must be gone before the new FFmpeg connects (else both drop and flap).
    previous.ws.close(4000, 'replaced by a newer publish');
    previous.ffmpeg?.kill();
    await Promise.race([previous.gone, new Promise((r) => setTimeout(r, 3000))]);
  }
  if (active.get(key) !== entry || ws.readyState !== ws.OPEN) {
    // Replaced or closed while waiting.
    if (active.get(key) === entry) active.delete(key);
    stream.destroy();
    markGone();
    return;
  }
  const target = `${config.liveRtmpLocal}/live/${key}?sign=${signPublish(`/live/${key}`, 120)}`;
  // Stream copy, small probe: the FLV header and codec configs arrive first.
  const ffmpeg = spawn(
    config.ffmpegPath,
    [
      '-hide_banner', '-loglevel', 'error',
      '-probesize', '256k', '-analyzeduration', '2000000',
      '-f', 'flv', '-i', 'pipe:0',
      '-c', 'copy', '-f', 'flv', target,
    ],
    { stdio: ['pipe', 'ignore', 'pipe'], windowsHide: true },
  );
  entry.ffmpeg = ffmpeg;
  log.info({ key }, 'live ingest started');

  let stderr = '';
  ffmpeg.stderr?.on('data', (d: Buffer) => {
    stderr = (stderr + d.toString()).slice(-2000);
  });

  // The WebSocket stream respects back-pressure from FFmpeg's stdin.
  stream.pipe(ffmpeg.stdin!);
  stream.on('error', () => ffmpeg.stdin?.end());
  ffmpeg.stdin?.on('error', () => {}); // EPIPE when FFmpeg exits first.

  const watchdog = setInterval(() => {
    if (ws.readyState === ws.OPEN && ffmpeg.stdin && ffmpeg.stdin.writableLength > MAX_BACKLOG_BYTES) {
      log.warn({ key }, 'live ingest backlog too large; closing');
      ws.close(1011, 'relay stalled');
    }
  }, 2000);

  ffmpeg.on('exit', (code) => {
    clearInterval(watchdog);
    if (active.get(key) === entry) active.delete(key);
    markGone();
    if (ws.readyState === ws.OPEN) ws.close(1011, 'relay publish ended');
    log.info({ key, code, stderr: stderr.replace(/sign=[^\s&]+/g, 'sign=<redacted>') }, 'live ingest ended');
  });
  ws.on('close', () => {
    // Let FFmpeg flush what it has, then finish the publish (end of stdin = EOF).
    ffmpeg.stdin?.end();
    setTimeout(() => ffmpeg.kill(), 5000).unref();
  });
}
