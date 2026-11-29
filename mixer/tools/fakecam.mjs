// A synthetic phone for smoothness tests: a live 30 fps test pattern
// (H.264 baseline, 2 s GOP, AAC) sent as MPEG-TS over the camera socket, with
// optional WiFi-like burstiness: every second the data is held back for
// <stallMs> and then released at once (the A12 showed ~240 ms stalls).
// Pairs itself through the control socket.
// Usage: node fakecam.mjs <key> [seconds=60] [stallMs=0] [size=1280x720]
import { spawn } from 'node:child_process';
import WebSocket from 'ws';

const [key, secondsArg, stallArg, size = '1280x720'] = process.argv.slice(2);
const seconds = Number(secondsArg ?? 60);
const stallMs = Number(stallArg ?? 0);

const admin = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
await new Promise((r, j) => { admin.on('open', r); admin.on('error', j); });
const paired = await new Promise((r) => {
  admin.on('message', (d, bin) => {
    if (bin) return;
    const m = JSON.parse(d.toString());
    if (m.type === 'paired') r(m);
  });
  admin.send(JSON.stringify({ type: 'pairDevice', name: 'FakeCam' }));
});
admin.close();

const url = paired.url.replace(/ws:\/\/[^/]+/, `ws://127.0.0.1:${process.env.CAMERA_PORT ?? 9000}`);
const ws = new WebSocket(url);
await new Promise((r, j) => { ws.on('open', r); ws.on('error', j); });
ws.send(JSON.stringify({ type: 'hello', deviceId: `fake-${paired.deviceId}`, name: 'FakeCam', model: 'node', app: 'test' }));
const ff = spawn('ffmpeg', [
  '-hide_banner', '-loglevel', 'error', '-re',
  '-f', 'lavfi', '-i', `testsrc2=size=${size}:rate=30`,
  '-f', 'lavfi', '-i', 'sine=frequency=440:sample_rate=48000',
  '-c:v', 'libx264', '-profile:v', 'baseline', '-preset', 'veryfast', '-tune', 'zerolatency', '-g', '60', '-b:v', '2500k',
  '-c:a', 'aac', '-ac', '2', '-b:a', '128k', '-f', 'mpegts', '-flush_packets', '1', 'pipe:1',
]);
let held = [];
let holding = false;
ff.stdout.on('data', (chunk) => {
  if (ws.readyState !== 1) return;
  if (holding) held.push(chunk);
  else ws.send(chunk);
});
let stallTimer;
if (stallMs > 0) {
  stallTimer = setInterval(() => {
    holding = true;
    setTimeout(() => {
      holding = false;
      for (const c of held.splice(0)) ws.send(c);
    }, stallMs);
  }, 1000);
}
console.log('fake camera', paired.deviceId, 'streaming for', seconds, 's, stall', stallMs, 'ms');
setTimeout(() => {
  clearInterval(stallTimer);
  ff.kill();
  ws.close();
  // Unpair so test cameras don't pile up in the device list.
  const a = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
  a.on('open', () => {
    a.send(JSON.stringify({ type: 'revokeDevice', deviceId: paired.deviceId }));
    setTimeout(() => process.exit(0), 500);
  });
}, seconds * 1000);
