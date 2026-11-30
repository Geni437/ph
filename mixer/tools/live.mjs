// Minimal live run: pair N fake cameras, put A on program, goLive, stay live
// for <seconds>, then stopLive. Usage: node live.mjs <key> <rtmpUrl> <seconds> [cams]
import { spawn } from 'node:child_process';
import WebSocket from 'ws';

const [key, rtmpUrl, secondsArg, camsArg] = process.argv.slice(2);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
let seq = 0;
let state;
const waiters = [];
admin.on('message', (d, bin) => {
  if (bin) return;
  const m = JSON.parse(d.toString());
  if (m.type === 'state') state = m;
  else if (m.type === 'needRtmpUrl') console.log('needRtmpUrl');
  waiters.splice(0).forEach((w) => w(m));
});
const next = (type) => new Promise((r) => { const f = (m) => (m.type === type ? r(m) : waiters.push(f)); waiters.push(f); });
const send = async (cmd) => { const p = next('ack'); admin.send(JSON.stringify({ ...cmd, id: String(++seq) })); return p; };
await new Promise((r) => admin.on('open', r));
const ff = [];
const letters = ['A', 'B', 'C'].slice(0, Number(camsArg ?? 1));
let first;
for (const L of letters) {
  const p = next('paired');
  admin.send(JSON.stringify({ type: 'pairDevice', name: `Cam ${L}`, id: String(++seq) }));
  const paired = await p;
  first ??= paired.deviceId;
  const ws = new WebSocket(paired.url.replace(/ws:\/\/[^/]+/, `ws://127.0.0.1:${process.env.CAMERA_PORT ?? 9000}`));
  ws.on('open', () => {
    const f = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-re', '-stream_loop', '-1', '-i', `media/cam${L}.ts`, '-c', 'copy', '-f', 'mpegts', 'pipe:1']);
    f.stdout.on('data', (c) => ws.readyState === 1 && ws.send(c));
    ff.push(f);
  });
}
await sleep(Number(process.env.PRELIVE_MS ?? 4000));
await send({ type: 'setPreview', cameraId: first });
await send({ type: 'cut' });
console.log('goLive', JSON.stringify(await send({ type: 'goLive', rtmpUrl })));
const end = Date.now() + Number(secondsArg) * 1000;
while (Date.now() < end) {
  await sleep(5000);
  console.log('live', JSON.stringify(state.live));
}
await send({ type: 'stopLive' });
await sleep(2500);
console.log('after stop', JSON.stringify(state.live));
ff.forEach((f) => f.kill());
process.exit(0);
