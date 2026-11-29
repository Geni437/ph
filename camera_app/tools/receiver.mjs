// Test receiver for the Awaken Camera spike.
// Usage: node receiver.mjs [port]   then type: low | high | program | preview | off
import { createWriteStream, mkdirSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { join } from 'node:path';
import { WebSocketServer } from 'ws';

const port = Number(process.argv[2] ?? 9000);
const dir = join(import.meta.dirname, 'captures');
mkdirSync(dir, { recursive: true });

let current = null;
const wss = new WebSocketServer({ port });
console.log(`listening on ws://0.0.0.0:${port}`);

wss.on('connection', (ws, req) => {
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  const ts = createWriteStream(join(dir, `capture-${stamp}.ts`));
  const log = createWriteStream(join(dir, `capture-${stamp}.log.jsonl`));
  let offset = 0;
  let second = 0;
  current = { ws, log };
  console.log(`camera connected from ${req.socket.remoteAddress} -> capture-${stamp}.ts`);

  ws.on('message', (data, isBinary) => {
    const t = Date.now();
    if (isBinary) {
      log.write(JSON.stringify({ t, off: offset, n: data.length }) + '\n');
      ts.write(data);
      offset += data.length;
      second += data.length;
    } else {
      const msg = JSON.parse(data.toString());
      log.write(JSON.stringify({ t, off: offset, meta: msg }) + '\n');
      if (msg.type === 'kf' && (msg.firstOfEncoder || process.env.VERBOSE)) {
        console.log(`keyframe ${msg.width}x${msg.height} capture->arrival ${t - msg.captureWallMs} ms` +
          (msg.switchMs >= 0 ? `, phone-side switch ${msg.switchMs} ms` : ''));
      }
    }
  });
  const timer = setInterval(() => {
    console.log(`${(second * 8 / 1000 / 5).toFixed(0)} kbit/s, total ${(offset / 1e6).toFixed(1)} MB`);
    second = 0;
  }, 5000);
  ws.on('close', () => {
    clearInterval(timer);
    ts.end();
    log.end();
    console.log('camera disconnected');
    if (current?.ws === ws) current = null;
  });
});

createInterface({ input: process.stdin }).on('line', (line) => {
  const cmd = line.trim();
  if (!current) return console.log('no camera connected');
  let msg;
  if (cmd === 'low' || cmd === 'high') msg = { type: 'tier', tier: cmd };
  else if (['program', 'preview', 'off'].includes(cmd)) msg = { type: 'tally', state: cmd };
  else return console.log('commands: low | high | program | preview | off');
  current.log.write(JSON.stringify({ t: Date.now(), cmd: msg }) + '\n');
  current.ws.send(JSON.stringify(msg));
  console.log(`sent ${JSON.stringify(msg)}`);
});
