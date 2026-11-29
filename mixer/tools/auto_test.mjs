// Checks that AUTO blends: puts A on program, B on preview, runs a slow auto
// and saves every program monitor frame. Usage: node auto_test.mjs <key> [durationMs]
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import WebSocket from 'ws';

const [key, durArg] = process.argv.slice(2);
const duration = Number(durArg ?? 3000);
const OUT = new URL('./out/auto_test/', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:9001/control?key=${key}`);
admin.binaryType = 'nodebuffer';
let seq = 0;
const waiters = [];
let frames = null;
let t0 = 0;
admin.on('message', (d, bin) => {
  if (bin) {
    if (d[0] === 0 && frames) frames.push([performance.now() - t0, Buffer.from(d.subarray(37))]);
    return;
  }
  const m = JSON.parse(d.toString());
  waiters.splice(0).forEach((w) => w(m));
});
const next = (type) => new Promise((r) => { const f = (m) => (m.type === type ? r(m) : waiters.push(f)); waiters.push(f); });
const send = async (cmd) => { const p = next('ack'); admin.send(JSON.stringify({ ...cmd, id: String(++seq) })); return p; };
await new Promise((r) => admin.on('open', r));
const ids = {};
const ff = [];
for (const L of ['A', 'B']) {
  const p = next('paired');
  admin.send(JSON.stringify({ type: 'pairDevice', name: `Cam ${L}`, id: String(++seq) }));
  const paired = await p;
  ids[L] = paired.deviceId;
  const ws = new WebSocket(paired.url.replace(/ws:\/\/[^/]+/, 'ws://127.0.0.1:9000'));
  ws.on('open', () => {
    const f = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-re', '-stream_loop', '-1', '-i', `media/cam${L}.ts`, '-c', 'copy', '-f', 'mpegts', 'pipe:1']);
    f.stdout.on('data', (c) => ws.readyState === 1 && ws.send(c));
    ff.push(f);
  });
}
await sleep(5000);
frames = [];
t0 = performance.now();
await send({ type: 'setPreview', cameraId: ids.A });
await send({ type: 'cut' });
console.log('cut at', Math.round(performance.now() - t0));
await sleep(1500);
await send({ type: 'setPreview', cameraId: ids.B });
console.log('setPreview B at', Math.round(performance.now() - t0));
await sleep(1500);
console.log('auto at', Math.round(performance.now() - t0));
await send({ type: 'auto', durationMs: duration });
await sleep(duration + 1000);
console.log('auto back to A at', Math.round(performance.now() - t0));
await send({ type: 'auto', durationMs: duration });
await sleep(duration + 1000);
for (const [t, j] of frames) writeFileSync(`${OUT}${String(Math.round(t)).padStart(5, '0')}ms.jpg`, j);
console.log('frames', frames.length);
ff.forEach((f) => f.kill());
process.exit(0);
