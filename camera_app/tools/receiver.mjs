// Test mixer for the Awaken Camera app (mixer/PROTOCOL.md §1).
// Usage: node receiver.mjs [--port 9000] [--token <token>]
// Prints hello/status; type: low | high | program | preview | off | error <message>
// Each connection's MPEG-TS is saved to captures/.
import { createServer } from 'node:http';
import { createWriteStream, mkdirSync } from 'node:fs';
import { createInterface } from 'node:readline';
import { join } from 'node:path';
import { WebSocketServer } from 'ws';

const args = process.argv.slice(2);
const opt = (name, fallback) => {
  const i = args.indexOf(`--${name}`);
  return i >= 0 ? args[i + 1] : fallback;
};
const port = Number(opt('port', 9000));
const token = opt('token', process.env.TOKEN ?? 'test-token');
const dir = join(import.meta.dirname, 'captures');
mkdirSync(dir, { recursive: true });

const server = createServer();
const wss = new WebSocketServer({ noServer: true });
let current = null;

server.on('upgrade', (req, socket, head) => {
  const url = new URL(req.url, 'http://x');
  if (url.pathname !== '/camera' || url.searchParams.get('token') !== token) {
    console.log(`${new Date().toISOString()} refused ${url.pathname} (bad token) -> 401`);
    socket.end('HTTP/1.1 401 Unauthorized\r\nConnection: close\r\nContent-Length: 0\r\n\r\n');
    return;
  }
  wss.handleUpgrade(req, socket, head, (ws) => wss.emit('connection', ws, req));
});

wss.on('connection', (ws, req) => {
  const stamp = new Date().toISOString().replace(/[:.]/g, '-');
  const ts = createWriteStream(join(dir, `capture-${stamp}.ts`));
  let total = 0;
  let window = 0;
  let sawBinaryBeforeHello = false;
  let hello = null;
  current = { ws };
  console.log(`${new Date().toISOString()} camera connected from ${req.socket.remoteAddress} -> capture-${stamp}.ts`);

  ws.on('message', (data, isBinary) => {
    if (isBinary) {
      if (!hello) sawBinaryBeforeHello = true;
      ts.write(data);
      total += data.length;
      window += data.length;
      return;
    }
    const msg = JSON.parse(data.toString());
    if (msg.type === 'hello') {
      hello = msg;
      console.log(`hello ${JSON.stringify(msg)}${sawBinaryBeforeHello ? '  !! binary arrived before hello' : ''}`);
    } else if (msg.type === 'status') {
      console.log(`status ${JSON.stringify(msg)}`);
    } else {
      console.log(`other ${JSON.stringify(msg)}`);
    }
  });
  const timer = setInterval(() => {
    console.log(`${(window * 8 / 1000 / 5).toFixed(0)} kbit/s, total ${(total / 1e6).toFixed(1)} MB`);
    window = 0;
  }, 5000);
  ws.on('close', (code) => {
    clearInterval(timer);
    ts.end();
    console.log(`${new Date().toISOString()} camera disconnected (${code})`);
    if (current?.ws === ws) current = null;
  });
});

server.listen(port, () => console.log(`test mixer on ws://0.0.0.0:${port}/camera?token=${token}`));

createInterface({ input: process.stdin }).on('line', (line) => {
  const cmd = line.trim();
  if (!current) return console.log('no camera connected');
  let msg;
  if (cmd === 'low' || cmd === 'high') msg = { type: 'tier', tier: cmd };
  else if (['program', 'preview', 'off'].includes(cmd)) msg = { type: 'tally', state: cmd };
  else if (cmd.startsWith('error ')) msg = { type: 'error', message: cmd.slice(6) };
  else return console.log('commands: low | high | program | preview | off | error <message>');
  current.ws.send(JSON.stringify(msg));
  console.log(`sent ${JSON.stringify(msg)}`);
});
