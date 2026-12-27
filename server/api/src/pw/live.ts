// Awaken Prayer Watch live engine. One session per watch:
//   pray   the slot's member streams 16 kHz mono s16le 20 ms frames
//   listen anyone signed in; gets JSON state, may Amen and ask to join
//   join   a listener the person praying admitted; their frames are mixed in
// The mix is written every 20 ms into FFmpeg, which publishes AAC to the
// relay at /live/pw-<watchId>; listeners play the relay's HLS. Only the
// joiner and the person praying exchange raw audio (they need low latency).
import { spawn, type ChildProcess } from 'node:child_process';
import type { IncomingMessage, Server } from 'node:http';
import type { Duplex } from 'node:stream';
import { WebSocketServer, type WebSocket } from 'ws';
import { config } from '../config.js';
import { pool } from '../db/pool.js';
import { signPublish } from '../live_ingest.js';
import { bearerFrom, verifySupabaseToken, type PwUser } from './auth.js';
import { mixFrames, toFrame } from './mix.js';
import { getSlot, getWatchSlots, type PwSlot } from './slots.js';
import { idle, liveByWatch, type LiveSnapshot } from './state.js';

export const PATH_RE = /^\/api\/pw\/live\/([0-9a-f-]{36})$/i;
const DROP_MS = Number(process.env.PW_DROP_MS ?? 20_000);
const EARLY_MS = 10 * 60_000;
const MAX_QUEUE = 25; // half a second of audio per input

type Log = { info: (o: object, m: string) => void; warn: (o: object, m: string) => void };
type Publisher = { write: (frame: Int16Array) => void; stop: () => void };

type Current = {
  slot: PwSlot;
  rowId: number;
  startedAt: Date;
  lastPrayAt: number;
  amens: number;
  peak: number;
  pointIndex: number;
  prayQ: Int16Array[];
  joinQ: Int16Array[];
  joiner: { ws: WebSocket; userId: string } | null;
  asks: Map<string, WebSocket>;
};

class Session {
  readonly listeners = new Map<WebSocket, { userId: string; name: string }>();
  readonly prayBySlot = new Map<string, WebSocket>();
  cur: Current | null = null;
  publisher: Publisher | null = null;
  stopTimer: NodeJS.Timeout | null = null;
  tick: NodeJS.Timeout;
  heartbeat: NodeJS.Timeout;
  token: string;

  constructor(readonly watchId: string, token: string, private log: Log) {
    this.token = token;
    this.tick = setInterval(() => this.onTick(), 20);
    this.heartbeat = setInterval(() => this.broadcast(), 10_000);
  }

  snapshot(): LiveSnapshot {
    if (!this.cur) return { ...idle(), listeners: this.listeners.size };
    return {
      live: true,
      slotId: this.cur.slot.id,
      memberName: this.cur.slot.memberName,
      startedAt: this.cur.startedAt.toISOString(),
      listeners: this.listeners.size,
      amens: this.cur.amens,
      pointIndex: this.cur.pointIndex,
    };
  }

  broadcast() {
    const snap = this.snapshot();
    liveByWatch.set(this.watchId, snap);
    const msg = JSON.stringify({ type: 'state', ...snap });
    for (const ws of this.listeners.keys()) send(ws, msg);
    for (const ws of this.prayBySlot.values()) send(ws, msg);
  }

  addListener(ws: WebSocket, user: PwUser, name: string) {
    this.listeners.set(ws, { userId: user.userId, name });
    if (this.cur && this.listeners.size > this.cur.peak) this.cur.peak = this.listeners.size;
    ws.on('message', (data, isBinary) => {
      const cur = this.cur;
      if (isBinary) {
        if (cur?.joiner?.ws === ws) {
          const f = toFrame(data as Buffer);
          if (f) {
            push(cur.joinQ, f);
            const pray = this.prayBySlot.get(cur.slot.id);
            if (pray) sendBin(pray, data as Buffer);
          }
        }
        return;
      }
      const msg = parse(data);
      if (!msg || !cur) return;
      if (msg.type === 'amen') {
        cur.amens++;
        this.broadcast();
      } else if (msg.type === 'ask') {
        cur.asks.set(user.userId, ws);
        const pray = this.prayBySlot.get(cur.slot.id);
        if (pray) send(pray, JSON.stringify({ type: 'ask', userId: user.userId, name }));
      } else if (msg.type === 'leave' && cur.joiner?.ws === ws) {
        cur.joiner = null;
        cur.joinQ.length = 0;
      }
    });
    ws.on('close', () => {
      this.listeners.delete(ws);
      if (this.cur?.joiner?.ws === ws) this.cur.joiner = null;
      this.broadcast();
      this.maybeDispose();
    });
    this.broadcast();
  }

  addPray(ws: WebSocket, slot: PwSlot) {
    const previous = this.prayBySlot.get(slot.id);
    if (previous && previous !== ws) {
      send(previous, JSON.stringify({ type: 'replaced' }));
      previous.close(4001, 'replaced');
    }
    this.prayBySlot.set(slot.id, ws);
    ws.on('message', (data, isBinary) => {
      if (isBinary) return void this.onPrayFrame(slot, data as Buffer);
      const msg = parse(data);
      const cur = this.cur;
      if (!msg || !cur || cur.slot.id !== slot.id) return;
      if (msg.type === 'point' && Number.isInteger(msg.index)) {
        cur.pointIndex = Math.max(0, Math.min(50, msg.index as number));
        this.broadcast();
      } else if (msg.type === 'admit' || msg.type === 'deny') {
        const asker = cur.asks.get(String(msg.userId));
        cur.asks.delete(String(msg.userId));
        if (!asker || asker.readyState !== asker.OPEN) return;
        if (msg.type === 'admit') {
          if (cur.joiner) send(cur.joiner.ws, JSON.stringify({ type: 'ended', reason: 'replaced' }));
          cur.joiner = { ws: asker, userId: String(msg.userId) };
          send(asker, JSON.stringify({ type: 'admitted' }));
        } else {
          send(asker, JSON.stringify({ type: 'denied' }));
        }
      } else if (msg.type === 'end') {
        void this.end('ended');
      }
    });
    ws.on('close', () => {
      if (this.prayBySlot.get(slot.id) === ws) this.prayBySlot.delete(slot.id);
      this.maybeDispose();
    });
    send(ws, JSON.stringify({ type: 'state', ...this.snapshot() }));
  }

  private starting: Promise<void> | null = null;
  private async onPrayFrame(slot: PwSlot, buf: Buffer) {
    const now = Date.now();
    if (now < slot.startsAt.getTime() || now >= slot.endsAt.getTime()) return;
    const f = toFrame(buf);
    if (!f) return;
    if (this.cur && this.cur.slot.id !== slot.id) {
      if (now < this.cur.slot.endsAt.getTime()) return; // someone else's hour is still running
      await this.end('handover');
    }
    if (!this.cur) {
      this.starting ??= this.begin(slot).finally(() => (this.starting = null));
      await this.starting;
    }
    const cur = this.cur as Current | null;
    if (!cur || cur.slot.id !== slot.id) return;
    cur.lastPrayAt = now;
    push(cur.prayQ, f);
    if (cur.joiner) sendBin(cur.joiner.ws, buf);
  }

  private async begin(slot: PwSlot) {
    const open = await pool.query('select id, started_at, amen_count, peak_listeners from pw_sessions where slot_id = $1 and ended_at is null', [slot.id]);
    let row = open.rows[0];
    if (!row) {
      const ins = await pool.query(
        'insert into pw_sessions (watch_id, slot_id, member_id) values ($1, $2, $3) returning id, started_at, amen_count, peak_listeners',
        [slot.watchId, slot.id, slot.memberId],
      );
      row = ins.rows[0];
    }
    this.cur = {
      slot,
      rowId: Number(row.id),
      startedAt: new Date(row.started_at),
      lastPrayAt: Date.now(),
      amens: Number(row.amen_count),
      peak: Math.max(Number(row.peak_listeners), this.listeners.size),
      pointIndex: 0,
      prayQ: [],
      joinQ: [],
      joiner: null,
      asks: new Map(),
    };
    if (this.stopTimer) {
      clearTimeout(this.stopTimer);
      this.stopTimer = null;
    }
    this.publisher ??= startPublisher(this.watchId, this.log);
    this.log.info({ watchId: this.watchId, slotId: slot.id }, 'prayer watch live');
    this.broadcast();
  }

  async end(reason: 'ended' | 'dropped' | 'handover') {
    const cur = this.cur;
    if (!cur) return;
    this.cur = null;
    await pool.query(
      'update pw_sessions set ended_at = now(), end_reason = $2, amen_count = $3, peak_listeners = greatest(peak_listeners, $4) where id = $1 and ended_at is null',
      [cur.rowId, reason, cur.amens, cur.peak],
    ).catch((e) => this.log.warn({ err: String(e) }, 'pw session close failed'));
    const msg = JSON.stringify({ type: 'ended', reason });
    for (const ws of this.listeners.keys()) send(ws, msg);
    const pray = this.prayBySlot.get(cur.slot.id);
    if (pray) send(pray, msg);
    if (reason === 'handover' || reason === 'dropped') {
      const slots = await getWatchSlots(this.watchId, this.token).catch(() => []);
      const next = slots.find((s) => s.startsAt.getTime() >= cur.slot.endsAt.getTime() - 1000 && s.id !== cur.slot.id);
      if (next) {
        const h = JSON.stringify({ type: 'handover', next: { slotId: next.id, memberName: next.memberName, startsAt: next.startsAt.toISOString() } });
        for (const ws of this.listeners.keys()) send(ws, h);
      }
    }
    // Keep publishing silence briefly so the next person can pick up the same stream.
    this.stopTimer = setTimeout(() => {
      if (!this.cur) {
        this.publisher?.stop();
        this.publisher = null;
      }
    }, 5000);
    this.broadcast();
  }

  private onTick() {
    const cur = this.cur;
    if (!cur) return;
    const now = Date.now();
    if (now - cur.lastPrayAt > DROP_MS) return void this.end('dropped');
    if (now >= cur.slot.endsAt.getTime()) return void this.end('handover');
    this.publisher?.write(mixFrames(cur.prayQ.shift() ?? null, cur.joinQ.shift() ?? null));
  }

  maybeDispose() {
    if (this.cur || this.listeners.size || this.prayBySlot.size) return;
    clearInterval(this.tick);
    clearInterval(this.heartbeat);
    if (this.stopTimer) clearTimeout(this.stopTimer);
    this.publisher?.stop();
    sessions.delete(this.watchId);
    liveByWatch.delete(this.watchId);
  }
}

const sessions = new Map<string, Session>();

function startPublisher(watchId: string, log: Log): Publisher {
  if (process.env.PW_FFMPEG === 'stub' || !config.rtmpPublishSecret) {
    return { write: () => {}, stop: () => {} };
  }
  const key = `pw-${watchId}`;
  const target = `${config.liveRtmpLocal}/live/${key}?sign=${signPublish(`/live/${key}`, 6 * 60 * 60)}`;
  const ffmpeg: ChildProcess = spawn(
    config.ffmpegPath,
    ['-hide_banner', '-loglevel', 'error', '-f', 's16le', '-ar', '16000', '-ac', '1', '-i', 'pipe:0',
      '-c:a', 'aac', '-b:a', '48k', '-ar', '48000', '-f', 'flv', target],
    { stdio: ['pipe', 'ignore', 'pipe'], windowsHide: true },
  );
  ffmpeg.stdin?.on('error', () => {});
  ffmpeg.stderr?.on('data', (d: Buffer) => log.warn({ watchId, ffmpeg: d.toString().slice(0, 300) }, 'pw publisher'));
  ffmpeg.on('exit', (code) => log.info({ watchId, code }, 'pw publisher stopped'));
  return {
    write: (frame) => {
      if (ffmpeg.stdin && !ffmpeg.stdin.destroyed && ffmpeg.stdin.writableLength < 512 * 1024) {
        ffmpeg.stdin.write(Buffer.from(frame.buffer, frame.byteOffset, frame.byteLength));
      }
    },
    stop: () => {
      ffmpeg.stdin?.end();
      setTimeout(() => ffmpeg.kill(), 2000).unref();
    },
  };
}

function push(q: Int16Array[], f: Int16Array) {
  q.push(f);
  if (q.length > MAX_QUEUE) q.splice(0, q.length - MAX_QUEUE);
}
function send(ws: WebSocket, msg: string) {
  if (ws.readyState === ws.OPEN) ws.send(msg);
}
function sendBin(ws: WebSocket, buf: Buffer) {
  if (ws.readyState === ws.OPEN && ws.bufferedAmount < 256 * 1024) ws.send(buf, { binary: true });
}
function parse(data: unknown): Record<string, unknown> | null {
  try {
    const v = JSON.parse(String(data));
    return v && typeof v === 'object' ? v : null;
  } catch {
    return null;
  }
}
function refuse(socket: Duplex, status: number, text: string) {
  socket.end(`HTTP/1.1 ${status} ${text}\r\nConnection: close\r\nContent-Length: 0\r\n\r\n`);
  setTimeout(() => socket.destroy(), 1000).unref();
}

export function attachPwLive(server: Server, log: Log) {
  const wss = new WebSocketServer({ noServer: true, maxPayload: 64 * 1024 });
  server.on('upgrade', (req: IncomingMessage, socket: Duplex, head: Buffer) => {
    const url = new URL(req.url ?? '/', 'http://x');
    const match = PATH_RE.exec(url.pathname);
    if (!match) return; // live_ingest answers every other path
    socket.on('error', () => socket.destroy());
    void (async () => {
      const tok = bearerFrom(req);
      const user = tok ? await verifySupabaseToken(tok) : null;
      if (!user) return refuse(socket, 401, 'Unauthorized');
      const slot = await getSlot(match[1], user.token).catch(() => null);
      if (!slot) return refuse(socket, 404, 'Not Found');
      const role = url.searchParams.get('role') === 'pray' ? 'pray' : 'listen';
      const now = Date.now();
      if (role === 'pray' && (slot.memberId !== user.userId || now < slot.startsAt.getTime() - EARLY_MS || now >= slot.endsAt.getTime())) {
        return refuse(socket, 403, 'Forbidden');
      }
      const name = (url.searchParams.get('name') ?? 'A member').slice(0, 60);
      wss.handleUpgrade(req, socket, head, (ws) => {
        ws.on('error', () => {});
        let session = sessions.get(slot.watchId);
        if (!session) {
          session = new Session(slot.watchId, user.token, log);
          sessions.set(slot.watchId, session);
        }
        if (role === 'pray') {
          session.token = user.token;
          session.addPray(ws, slot);
        } else {
          session.addListener(ws, user, name);
        }
      });
    })().catch(() => refuse(socket, 500, 'Internal Server Error'));
  });
}
