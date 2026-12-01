// Graphics check: one fake camera on Program, then each graphic in turn,
// saving a Program monitor JPEG after each step to out/gfx_<step>.jpg.
// Usage: node graphics.mjs <key> <logo.png>  (CONTROL_PORT / CAMERA_PORT to override)
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync } from 'node:fs';
import WebSocket from 'ws';

const [key, logo] = process.argv.slice(2);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
let seq = 0;
let program;
const waiters = [];
admin.on('message', (d, bin) => {
  if (bin) {
    if (d[0] === 0) program = d.subarray(37);
    return;
  }
  const m = JSON.parse(d.toString());
  waiters.splice(0).forEach((w) => w(m));
});
const next = (type) => new Promise((r) => { const f = (m) => (m.type === type ? r(m) : waiters.push(f)); waiters.push(f); });
const send = async (cmd) => {
  const p = next('ack');
  admin.send(JSON.stringify({ ...cmd, id: String(++seq) }));
  const ack = await p;
  if (!ack.ok) console.log('NACK', cmd.type, ack.error);
  return ack;
};
await new Promise((r) => admin.on('open', r));
mkdirSync('out', { recursive: true });
const p = next('paired');
admin.send(JSON.stringify({ type: 'pairDevice', name: 'Cam A', id: String(++seq) }));
const paired = await p;
const ws = new WebSocket(paired.url.replace(/ws:\/\/[^/]+/, `ws://127.0.0.1:${process.env.CAMERA_PORT ?? 9000}`));
let ff;
ws.on('open', () => {
  ff = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-re', '-stream_loop', '-1', '-i', 'media/camA.ts', '-c', 'copy', '-f', 'mpegts', 'pipe:1']);
  ff.stdout.on('data', (c) => ws.readyState === 1 && ws.send(c));
});
await sleep(4000);
await send({ type: 'previewFrames', fps: 10 });
await send({ type: 'output', width: 1280, height: 720, videoKbps: 2500, audioKbps: 128, fps: 30 });
await sleep(1500);
await send({ type: 'setPreview', cameraId: paired.deviceId });
await send({ type: 'cut' });
const shot = async (name) => {
  await sleep(1500);
  if (program) writeFileSync(`out/gfx_${name}.jpg`, program);
  console.log('saved', name, program?.length);
};
await shot('0_clean');
await send({ type: 'lowerThird', visible: true, title: 'Pastor John Doe', subtitle: 'Sunday Service', color: '#E3B25C' });
await shot('1_lower_third_gold');
await send({ type: 'lowerThird', visible: false, title: 'Pastor John Doe', subtitle: 'Sunday Service' });
await send({ type: 'logo', visible: true, path: logo, position: 'topRight', size: 0.12 });
await shot('2_logo_top_right');
await send({ type: 'logo', visible: true, position: 'bottomLeft', size: 0.18 });
await shot('3_logo_bottom_left_large');
await send({ type: 'title', visible: true, title: 'Welcome to Sunday Service', subtitle: 'Awaken City Church', color: '#FFFFFF' });
await shot('4_title');
await send({ type: 'title', visible: false, title: '', subtitle: '' });
await send({ type: 'social', visible: true, handles: ['Instagram @awakencity', 'YouTube @awakencitychurch'], position: 'topLeft' });
await send({ type: 'ticker', visible: true, text: 'Prayer night this Wednesday at 7pm  •  Youth camp registration is open  •  Give online at awakencity.church', speed: 3 });
await shot('5_social_ticker_a');
await shot('6_social_ticker_b');
await send({ type: 'ticker', visible: true, position: 'top', color: '#111111' });
await send({ type: 'logo', visible: false });
await shot('7_ticker_top_black');
ff?.kill();
process.exit(0);
