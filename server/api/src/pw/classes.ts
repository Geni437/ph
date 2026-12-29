// Academy live classes. The teacher's desktop publishes camera + mic (and
// the speaking member's voice, mixed in) to the relay at live/class-<key>;
// members watch that HLS. This engine handles the room itself:
//   teacher  an admin; start/accept/lower/end; receives the speaker's audio
//   member   anyone who can see the class; raise/lower a hand; streams
//            16 kHz mono s16le 20 ms frames only while accepted as speaker
// One speaker at a time. Without a teacher for PW_CLASS_GRACE_MS (60 s) the
// class ends. Status live/ended is written with the teacher's sign-in.
import type { IncomingMessage, Server } from 'node:http';
import type { Duplex } from 'node:stream';
import { WebSocketServer, type WebSocket } from 'ws';
import { config } from '../config.js';
import { bearerFrom, isAdmin, verifySupabaseToken, type PwUser } from './auth.js';
import { toFrame } from './mix.js';
import { fixtureFile, getDisplayName, LookupError, rest } from './slots.js';

export const CLASS_PATH_RE = /^\/api\/pw\/class\/([0-9a-f-]{36})$/i;
const GRACE_MS = Number(process.env.PW_CLASS_GRACE_MS ?? 60_000);
const HAND_GAP_MS = 1000;
const UUID = /^[0-9a-f-]{36}$/i;

type Log = { info: (o: object, m: string) => void; warn: (o: object, m: string) => void };
export type ClassRow = { id: string; title: string; status: string };
export type ClassLive = { live: boolean; speakerName: string | null; attendees: number };

/** The relay path's key: class-<first 12 hex digits of the id>. */
export const classStreamKey = (id: string) => `class-${id.replace(/-/g, '').slice(0, 12).toLowerCase()}`;
export function classHlsUrl(id: string): string | null {
  return config.liveHlsBase ? `${config.liveHlsBase.replace(/\/$/, '')}/hls/live/${classStreamKey(id)}/index.m3u8` : null;
}

export async function getClass(id: string, token: string): Promise<ClassRow | null> {
  if (!UUID.test(id)) return null;
  const fx = fixtureFile();
  if (fx) return (fx.classes?.find((c) => c.id === id) as ClassRow | undefined) ?? null;
  const rows = (await rest(`bible_study_live_classes?id=eq.${id}&select=id,title,status`, token)) as ClassRow[];
  return rows[0] ?? null;
}

async function setStatus(id: string, status: 'live' | 'ended', token: string, log: Log) {
  if (config.pwTestJwtSecret || !config.supabaseUrl || !config.supabaseAnonKey) return;
  const at = new Date().toISOString();
  try {
    const res = await fetch(`${config.supabaseUrl}/rest/v1/bible_study_live_classes?id=eq.${id}`, {
      method: 'PATCH',
      headers: {
        apikey: config.supabaseAnonKey,
        authorization: `Bearer ${token}`,
        'content-type': 'application/json',
        prefer: 'return=minimal',
      },
      body: JSON.stringify(status === 'live' ? { status, started_at: at, ended_at: null } : { status, ended_at: at }),
      signal: AbortSignal.timeout(5000),
    });
    if (!res.ok) log.warn({ id, status: res.status }, 'class status not saved');
  } catch (e) {
    log.warn({ id, err: String(e) }, 'class status not saved');
  }
}

export const liveByClass = new Map<string, ClassLive>();

type Member = { userId: string; name: string; lastHand: number };

class ClassSession {
  teacher: WebSocket | null = null;
  token = '';
  live = false;
  readonly members = new Map<WebSocket, Member>();
  readonly hands = new Map<string, string>(); // userId -> name, in order raised
  speaker: { ws: WebSocket; userId: string; name: string } | null = null;
  graceTimer: NodeJS.Timeout | null = null;
  heartbeat = setInterval(() => this.broadcast(), 10_000);

  constructor(readonly id: string, private log: Log) {}

  broadcast() {
    const base = {
      type: 'state',
      live: this.live,
      speakerId: this.speaker?.userId ?? null,
      speakerName: this.speaker?.name ?? null,
      attendees: this.members.size,
    };
    liveByClass.set(this.id, { live: this.live, speakerName: base.speakerName, attendees: base.attendees });
    if (this.teacher) {
      send(this.teacher, JSON.stringify({
        ...base,
        hands: [...this.hands].map(([userId, name]) => ({ userId, name })),
        names: [...this.members.values()].map((m) => m.name),
      }));
    }
    for (const [ws, m] of this.members) send(ws, JSON.stringify({ ...base, raised: this.hands.has(m.userId) }));
  }

  setSpeaker(next: { ws: WebSocket; userId: string; name: string } | null) {
    const prev = this.speaker;
    if (prev && prev.userId !== next?.userId) send(prev.ws, JSON.stringify({ type: 'speaking', on: false }));
    this.speaker = next;
    if (next && next.userId !== prev?.userId) send(next.ws, JSON.stringify({ type: 'speaking', on: true }));
  }

  addTeacher(ws: WebSocket, user: PwUser) {
    if (this.teacher && this.teacher !== ws) this.teacher.close(4000, 'replaced');
    this.teacher = ws;
    this.token = user.token;
    if (this.graceTimer) clearTimeout(this.graceTimer);
    this.graceTimer = null;
    ws.on('message', (data, isBinary) => {
      if (isBinary) return;
      const msg = parse(data);
      if (!msg) return;
      if (msg.type === 'token' && typeof msg.token === 'string') {
        // The desktop sends its refreshed sign-in so status writes at the
        // end of a long class aren't made with an expired token.
        const fresh = msg.token;
        void verifySupabaseToken(fresh).then((u) => {
          if (u && u.userId === user.userId) this.token = u.token;
        });
        return;
      }
      if (msg.type === 'start' && !this.live) {
        this.live = true;
        void setStatus(this.id, 'live', this.token, this.log);
      } else if (msg.type === 'accept' && typeof msg.userId === 'string') {
        const entry = [...this.members].find(([, m]) => m.userId === msg.userId);
        if (!entry) return;
        this.hands.delete(entry[1].userId);
        this.setSpeaker({ ws: entry[0], userId: entry[1].userId, name: entry[1].name });
      } else if (msg.type === 'lower' && typeof msg.userId === 'string') {
        this.hands.delete(msg.userId);
        if (this.speaker?.userId === msg.userId) this.setSpeaker(null);
      } else if (msg.type === 'end') {
        return void this.end();
      }
      this.broadcast();
    });
    ws.on('close', () => {
      if (this.teacher !== ws) return;
      this.teacher = null;
      this.graceTimer = setTimeout(() => this.end(), GRACE_MS);
    });
    this.broadcast();
  }

  addMember(ws: WebSocket, user: PwUser, name: string) {
    const me: Member = { userId: user.userId, name, lastHand: 0 };
    this.members.set(ws, me);
    ws.on('message', (data, isBinary) => {
      if (isBinary) {
        if (this.speaker?.ws === ws && this.teacher && toFrame(data as Buffer)) sendBin(this.teacher, data as Buffer);
        return;
      }
      const msg = parse(data);
      if (!msg) return;
      const now = Date.now();
      if (msg.type === 'raise') {
        if (now - me.lastHand < HAND_GAP_MS || this.speaker?.ws === ws) return;
        me.lastHand = now;
        this.hands.set(me.userId, me.name);
      } else if (msg.type === 'lower') {
        this.hands.delete(me.userId);
        if (this.speaker?.ws === ws) this.setSpeaker(null);
      } else {
        return;
      }
      this.broadcast();
    });
    ws.on('close', () => {
      this.members.delete(ws);
      this.hands.delete(me.userId);
      if (this.speaker?.ws === ws) this.speaker = null;
      this.broadcast();
      this.maybeDispose();
    });
    this.broadcast();
  }

  end() {
    if (this.graceTimer) clearTimeout(this.graceTimer);
    this.graceTimer = null;
    if (this.live) void setStatus(this.id, 'ended', this.token, this.log);
    this.live = false;
    this.speaker = null;
    this.hands.clear();
    const msg = JSON.stringify({ type: 'ended' });
    for (const ws of this.members.keys()) send(ws, msg);
    if (this.teacher) send(this.teacher, msg);
    this.broadcast();
    this.maybeDispose(true);
  }

  maybeDispose(force = false) {
    if (!force && (this.teacher || this.members.size || this.live || this.graceTimer)) return;
    clearInterval(this.heartbeat);
    sessions.delete(this.id);
    liveByClass.delete(this.id);
  }
}

const sessions = new Map<string, ClassSession>();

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

export function attachPwClasses(server: Server, log: Log) {
  const wss = new WebSocketServer({ noServer: true, maxPayload: 64 * 1024 });
  server.on('upgrade', (req: IncomingMessage, socket: Duplex, head: Buffer) => {
    const url = new URL(req.url ?? '/', 'http://x');
    const match = CLASS_PATH_RE.exec(url.pathname);
    if (!match) return;
    socket.on('error', () => socket.destroy());
    void (async () => {
      const tok = bearerFrom(req);
      const user = tok ? await verifySupabaseToken(tok) : null;
      if (!user) return refuse(socket, 401, 'Unauthorized');
      const role = url.searchParams.get('role') === 'teacher' ? 'teacher' : 'member';
      if (role === 'teacher' && !(await isAdmin(user))) return refuse(socket, 403, 'Forbidden');
      let row: ClassRow | null;
      try {
        row = await getClass(match[1], user.token);
      } catch (e) {
        if (e instanceof LookupError) return refuse(socket, 503, 'Service Unavailable');
        throw e;
      }
      if (!row || row.status === 'cancelled') return refuse(socket, 404, 'Not Found');
      if (row.status === 'ended' && !sessions.get(row.id)?.live) {
        // Over for good: say so (a phone that missed the end stops waiting)
        // and never open a room that a start could bring back to life.
        return wss.handleUpgrade(req, socket, head, (ws) => {
          ws.on('error', () => {});
          ws.send(JSON.stringify({ type: 'ended' }));
          ws.close(1000, 'ended');
        });
      }
      const name = role === 'member'
        ? ((await getDisplayName(user.userId, user.token).catch(() => null)) ?? 'A member').slice(0, 60)
        : '';
      wss.handleUpgrade(req, socket, head, (ws) => {
        ws.on('error', () => {});
        let s = sessions.get(row.id);
        if (!s) {
          s = new ClassSession(row.id, log);
          sessions.set(row.id, s);
        }
        if (role === 'teacher') s.addTeacher(ws, user);
        else s.addMember(ws, user, name);
      });
    })().catch(() => refuse(socket, 500, 'Internal Server Error'));
  });
}
