// End-to-end check of the radio sound desk against a running dev stack (dev
// DB, api, media-relay and radio with the same RTMP_PUBLISH_SECRET): starts
// `kingdom_mixer --mode radio`, adds an input, goes live as `radiodesk`, and
// checks the station airs it and that real sound reaches the HLS stream.
//   API_AUTH_TOKEN=<token> node radio_desk.mjs [exe]
// Env: API_URL (http://127.0.0.1:3000), RELAY_HTTP (http://127.0.0.1:8000),
//      RADIO_INPUT (part of the input's name; default: first real input),
//      FILE (a local audio file: also played on a player strip, and then the
//      stream must be louder than -30 dB).
import { spawn, spawnSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import WebSocket from 'ws';

const exe = process.argv[2] ?? '../target/debug/kingdom_mixer.exe';
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const relay = process.env.RELAY_HTTP ?? 'http://127.0.0.1:8000';
const token = process.env.API_AUTH_TOKEN;
const key = 'radio-desk-e2e-key-0123456789';
const port = 9011;
const dir = mkdtempSync(join(tmpdir(), 'radio-desk-'));
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (ok, label) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}`);
  if (!ok) failures++;
};

const engine = spawn(exe, ['--mode', 'radio', '--control-port', String(port), '--launch-key', key, '--data-dir', dir, '--parent-pid', String(process.pid)], { stdio: ['ignore', 'inherit', 'inherit'] });
await sleep(2500);

const ws = new WebSocket(`ws://127.0.0.1:${port}/control?key=${key}`);
const seen = [];
const waiters = [];
ws.on('message', (d) => {
  const m = JSON.parse(d.toString());
  seen.push(m);
  waiters.splice(0).forEach((w) => w(m));
});
const next = (pred, ms = 15000) => new Promise((resolve, reject) => {
  const found = seen.find(pred);
  if (found) return resolve(found);
  const timer = setTimeout(() => reject(new Error('timed out')), ms);
  const f = (m) => (pred(m) ? (clearTimeout(timer), resolve(m)) : waiters.push(f));
  waiters.push(f);
});
let seq = 0;
const send = async (cmd) => {
  const id = String(++seq);
  ws.send(JSON.stringify({ ...cmd, id }));
  return next((m) => m.type === 'ack' && m.id === id);
};
await new Promise((r) => ws.on('open', r));
check((await next((m) => m.type === 'hello')).mode === 'radio', 'engine answers in radio mode');

await send({ type: 'listInputs' });
const { inputs } = await next((m) => m.type === 'inputs');
const want = process.env.RADIO_INPUT;
const input = inputs.find((i) => (want ? i.name.includes(want) : !i.virtual));
check(input, `an input to use (${input?.name}, ${input?.channels} ch); virtual ones last: ${inputs.map((i) => i.virtual).join(',')}`);
const added = await send({ type: 'addStrip', name: 'Mic 1', source: { kind: 'device', deviceId: input.id, channels: 'stereo' }, preset: 'laptopMic' });
check(added.ok, `strip added ${added.error ?? ''}`);
await sleep(1000);
const strip = (await next((m) => m.type === 'state' && m.strips.length >= 1)).strips[0];
check(strip.status === 'ok', `strip status ${strip.status} ${strip.error ?? ''}`);
const file = process.env.FILE;
if (file) {
  const p = await send({ type: 'addStrip', name: 'Player', source: { kind: 'player' } });
  const playerId = seen.find((m) => m.type === 'stripAdded' && m.id === p.id)?.stripId;
  const loaded = await send({ type: 'playerLoad', stripId: playerId, path: file, title: 'e2e', loop: true });
  check(loaded.ok, `file loaded on the player ${loaded.error ?? ''}`);
  check((await send({ type: 'playerPlay', stripId: playerId })).ok, 'player plays');
}
const meters = await next((m) => m.type === 'meters' && m.strips[strip.id]);
check(meters.master.peakDb !== null, `meters arrive (master peak ${meters.master.peakDb?.toFixed(1)} dB)`);

const res = await fetch(`${api}/api/live/publish-url`, {
  method: 'POST',
  headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
  body: JSON.stringify({ streamKey: 'radiodesk' }),
});
const target = await res.json();
check(target.wsUrl, `publish URL for radiodesk (${res.status})`);
const live = await send({ type: 'goLive', url: target.wsUrl });
check(live.ok, 'goLive accepted');
await next((m) => m.type === 'state' && m.live === 'live');
check(true, 'desk reports live');

let kind = '';
for (let i = 0; i < 20 && kind !== 'live'; i++) {
  await sleep(1000);
  kind = (await (await fetch(`${api}/api/radio/now`)).json()).kind;
}
check(kind === 'live', `station takes the desk (${kind})`);
await sleep(14000);
const playlist = await (await fetch(`${relay}/hls/radio/channel/index.m3u8`)).text();
const name = playlist.split(/\r?\n/).filter((l) => l.endsWith('.ts')).at(-1);
const seg = join(dir, 'seg.ts');
writeFileSync(seg, Buffer.from(await (await fetch(`${relay}/hls/radio/channel/${name}`)).arrayBuffer()));
const vd = spawnSync('ffmpeg', ['-hide_banner', '-i', seg, '-af', 'volumedetect', '-f', 'null', '-'], { encoding: 'utf8' }).stderr;
const max = Number(/max_volume: (-?[\d.]+)/.exec(vd)?.[1]);
const deskPeak = Math.max(...seen.filter((m) => m.type === 'meters').slice(-50).map((m) => m.master.peakDb ?? -100));
console.log(`     desk master peak over the last 5 s: ${deskPeak.toFixed(1)} dB`);
if (file) check(max > -30, `the stream carries the player (max ${max} dB)`);
else check(max > -80, `the stream carries the desk's sound (max ${max} dB; silence is -91)`);

await send({ type: 'stopLive' });
let after = 'live';
for (let i = 0; i < 20 && after === 'live'; i++) {
  await sleep(1000);
  after = (await (await fetch(`${api}/api/radio/now`)).json()).kind;
}
check(after !== 'live', `station returns to the schedule (${after})`);

ws.close();
engine.kill();
console.log(failures ? `${failures} failed` : 'all ok');
process.exitCode = failures ? 1 : 0;
