// Real-phone check: pairs a device, prints its localhost URL (for
// `adb reverse tcp:9000 tcp:9000`), waits for the phone to connect, puts it on
// program, and logs its state for <seconds>. Usage: node phone.mjs <key> [seconds]
import { mkdirSync, writeFileSync } from 'node:fs';
import WebSocket from 'ws';

const [key, secondsArg] = process.argv.slice(2);
const seconds = Number(secondsArg ?? 120);
const OUT = new URL('./out/phone/', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:9001/control?key=${key}`);
admin.binaryType = 'nodebuffer';
let seq = 0;
let state;
let program;
let tile;
const waiters = [];
admin.on('message', (d, bin) => {
  if (bin) {
    if (d[0] === 0) program = Buffer.from(d.subarray(37));
    if (d[0] === 2) tile = Buffer.from(d.subarray(37));
    return;
  }
  const m = JSON.parse(d.toString());
  if (m.type === 'state') state = m;
  waiters.splice(0).forEach((w) => w(m));
});
const next = (type) => new Promise((r) => { const f = (m) => (m.type === type ? r(m) : waiters.push(f)); waiters.push(f); });
const send = async (cmd) => { const p = next('ack'); admin.send(JSON.stringify({ ...cmd, id: String(++seq) })); return p; };
await new Promise((r) => admin.on('open', r));
const p = next('paired');
admin.send(JSON.stringify({ type: 'pairDevice', name: 'Phone', id: String(++seq) }));
const paired = await p;
const url = paired.url.replace(/ws:\/\/[^/]+/, 'ws://127.0.0.1:9000');
writeFileSync(`${OUT}url.txt`, url);
console.log('URL', url);
const cam = () => state?.cameras.find((c) => c.deviceId === paired.deviceId);
const t0 = Date.now();
while (!cam()?.connected && Date.now() - t0 < 180_000) await sleep(500);
if (!cam()?.connected) { console.log('phone never connected'); process.exit(1); }
console.log('connected after', Math.round((Date.now() - t0) / 1000), 's');
await sleep(4000);
await send({ type: 'setPreview', cameraId: paired.deviceId });
await send({ type: 'cut' });
const end = Date.now() + seconds * 1000;
let i = 0;
while (Date.now() < end) {
  await sleep(5000);
  const c = cam();
  console.log(JSON.stringify({ connected: c?.connected, tier: c?.tier, kbps: c?.kbps, batteryPct: c?.batteryPct, tempC: c?.tempC, thermal: c?.thermal, audioLevelDb: c?.audioLevelDb?.toFixed?.(1), program: state.program === paired.deviceId }));
  if (program) writeFileSync(`${OUT}program_${i}.jpg`, program);
  if (tile) writeFileSync(`${OUT}tile_${i}.jpg`, tile);
  i++;
}
console.log('done');
process.exit(0);
