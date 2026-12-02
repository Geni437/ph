// Local camera check (USB webcam / capture card): lists this PC's capture
// devices, adds the first video device (with the first microphone-like audio
// device), puts it on Program, saves Program JPEGs to out/local_*.jpg, then
// removes it. Usage: node local_cam.mjs <key> [video name contains] (CONTROL_PORT to override)
import { mkdirSync, writeFileSync } from 'node:fs';
import WebSocket from 'ws';

const [key, want] = process.argv.slice(2);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
let seq = 0;
let program;
let state;
const waiters = [];
admin.on('message', (d, bin) => {
  if (bin) {
    if (d[0] === 0) program = d.subarray(37);
    return;
  }
  const m = JSON.parse(d.toString());
  if (m.type === 'state') state = m;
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

const listed = next('localDevices');
await send({ type: 'listLocalDevices' });
const devices = await listed;
console.log('video:', devices.video.map((v) => v.name));
console.log('audio:', devices.audio.map((a) => a.name));
const video = devices.video.find((v) => !want || v.name.includes(want)) ?? devices.video[0];
const audio = devices.audio.find((a) => /microphone|mic|array/i.test(a.name) && !/steam/i.test(a.name));
console.log('using', video?.name, '+', audio?.name ?? 'no sound');

await send({ type: 'previewFrames', fps: 10 });
await send({ type: 'output', width: 1280, height: 720, videoKbps: 2500, audioKbps: 128, fps: 30 });
await send({ type: 'addLocalCamera', name: 'Capture test', videoPath: video.path, audioId: audio?.id });
await sleep(4000);
const cam = state.cameras.find((c) => c.kind === 'local');
console.log('state entry:', JSON.stringify({ id: cam.deviceId, connected: cam.connected, error: cam.error, hasAudio: cam.hasAudio }));
await send({ type: 'setPreview', cameraId: cam.deviceId });
await send({ type: 'cut' });
await send({ type: 'audio', source: cam.deviceId });
for (const n of [1, 2]) {
  await sleep(2000);
  if (program) writeFileSync(`out/local_${n}.jpg`, program);
  const now = state.cameras.find((c) => c.deviceId === cam.deviceId);
  console.log(`shot ${n}: program bytes ${program?.length}, camera fps-ish stats`, JSON.stringify(now?.stats ?? {}).slice(0, 160), 'audio dB', now?.audioLevelDb);
}
console.log('program is', state.program);
await send({ type: 'removeLocalCamera', deviceId: cam.deviceId });
await sleep(1500);
console.log('after remove, local cameras:', state.cameras.filter((c) => c.kind === 'local').length, 'program', state.program);
process.exit(0);
