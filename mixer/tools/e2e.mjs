// End-to-end harness for kingdom_mixer: a fake admin (control socket) and
// fake cameras that stream real H.264/AAC MPEG-TS at real-time pace
// (ffmpeg -re). Usage: node e2e.mjs <launchKey> <rtmpUrl> [liveSeconds]
import { spawn } from 'node:child_process';
import { mkdirSync, writeFileSync, appendFileSync } from 'node:fs';
import WebSocket from 'ws';

const [key, rtmpUrl, liveSecondsArg] = process.argv.slice(2);
const liveSeconds = Number(liveSecondsArg ?? 70);
const OUT = new URL('./out/', import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1');
mkdirSync(OUT, { recursive: true });
const log = (...a) => {
  const line = `${(performance.now() / 1000).toFixed(1).padStart(6)}s ${a.join(' ')}`;
  console.log(line);
  appendFileSync(`${OUT}log.txt`, line + '\n');
};
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

let state = null;
let latestProgram = null;
let pending = [];
let needRtmpUrl = 0;
const tiles = new Map();
const kindCounts = [0, 0, 0];
let autoFrames = null;
const admin = new WebSocket(`ws://127.0.0.1:9001/control?key=${key}`);
admin.binaryType = 'nodebuffer';
let seq = 0;
const send = (cmd) => {
  const id = String(++seq);
  admin.send(JSON.stringify({ ...cmd, id }));
  return new Promise((resolve) => pending.push({ id, resolve }));
};
admin.on('message', (data, isBinary) => {
  if (isBinary) {
    const kind = data[0];
    const dev = data.subarray(1, 37).toString().trim();
    const jpeg = data.subarray(37);
    kindCounts[kind]++;
    if (kind === 0 && autoFrames) autoFrames.push([performance.now(), Buffer.from(jpeg)]);
    if (kind === 0) latestProgram = jpeg;
    else if (kind === 2) tiles.set(dev, jpeg);
    return;
  }
  const m = JSON.parse(data.toString());
  if (m.type === 'state') state = m;
  else if (m.type === 'ack') {
    const p = pending.find((x) => x.id === m.id);
    pending = pending.filter((x) => x !== p);
    if (!m.ok) log('ACK FAIL', m.id, m.error);
    p?.resolve(m);
  } else if (m.type === 'needRtmpUrl') {
    needRtmpUrl++;
    log('<- needRtmpUrl');
  } else log('<-', JSON.stringify(m));
});
await new Promise((r, j) => { admin.on('open', r); admin.on('error', j); });
log('admin connected');
const saveProgram = async (name) => {
  latestProgram = null;
  for (let i = 0; i < 40 && !latestProgram; i++) await sleep(50);
  if (latestProgram) writeFileSync(`${OUT}${name}.jpg`, latestProgram);
  log('saved', name, latestProgram ? `${latestProgram.length}B` : 'NONE');
};

// ---- cameras ----
const cams = {};
function startCamera(letter, url) {
  const ws = new WebSocket(url);
  const cam = { letter, ws, msgs: [], ff: null };
  ws.on('open', () => {
    cam.ff = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-re', '-stream_loop', '-1', '-i', `media/cam${letter}.ts`, '-c', 'copy', '-f', 'mpegts', 'pipe:1']);
    cam.ff.stdout.on('data', (chunk) => ws.readyState === 1 && ws.send(chunk));
    ws.send(JSON.stringify({ type: 'status', batteryPct: 80 + letter.charCodeAt(0) % 10, tempC: 33.5, thermal: 'light', tier: 'low' }));
  });
  ws.on('message', (d) => { cam.msgs.push(d.toString()); log(`cam${letter} <-`, d.toString()); });
  ws.on('close', (code) => log(`cam${letter} closed ${code}`));
  ws.on('unexpected-response', (_req, res) => log(`cam${letter} rejected HTTP ${res.statusCode}`));
  ws.on('error', () => {});
  cams[letter] = cam;
  return cam;
}
function stopCamera(letter) {
  const c = cams[letter];
  c.ff?.kill();
  c.ws.close();
}

// Bad token is refused before the upgrade.
startCamera('X', 'ws://127.0.0.1:9000/camera?token=bogus');
await sleep(500);

const ids = {};
const urls = {};
for (const L of ['A', 'B', 'C']) {
  const p = new Promise((resolve) => {
    const h = (data, isBinary) => {
      if (isBinary) return;
      const m = JSON.parse(data.toString());
      if (m.type === 'paired') { admin.off('message', h); resolve(m); }
    };
    admin.on('message', h);
  });
  await send({ type: 'pairDevice', name: `Camera ${L}` });
  const paired = await p;
  ids[L] = paired.deviceId;
  urls[L] = paired.url.replace(/ws:\/\/[^/]+/, 'ws://127.0.0.1:9000');
  log(`paired ${L}`, paired.deviceId, paired.url.replace(/token=\w+/, 'token=…'));
  startCamera(L, paired.url.replace(/ws:\/\/[^/]+/, 'ws://127.0.0.1:9000'));
}
await sleep(6000);
log('state cameras:', JSON.stringify(state.cameras.map((c) => [c.name, c.connected, c.kbps, c.audioLevelDb?.toFixed?.(1)])));
log('tiles received from', [...tiles.keys()].join(','));
for (const [dev, jpeg] of tiles) writeFileSync(`${OUT}tile_${dev}.jpg`, jpeg);
await saveProgram('00_black_no_program');

await send({ type: 'setPreview', cameraId: ids.A });
await send({ type: 'cut' });
await sleep(800);
await saveProgram('01_cut_to_A');
await send({ type: 'setPreview', cameraId: ids.B });
autoFrames = [];
const autoStart = performance.now();
await send({ type: 'auto', durationMs: 800 });
await sleep(400);
await saveProgram('02_mid_auto_A_to_B');
await sleep(1200);
mkdirSync(`${OUT}auto/`, { recursive: true });
for (const [t, j] of autoFrames) writeFileSync(`${OUT}auto/${String(Math.round(t - autoStart)).padStart(5, '0')}ms.jpg`, j);
log('auto frames captured', autoFrames.length);
autoFrames = null;
await saveProgram('03_after_auto_B');
log('program/preview now', state.program === ids.B, state.preview === ids.A);
await send({ type: 'fadeToBlack', on: true });
await sleep(600);
await saveProgram('04_fade_to_black');
await send({ type: 'fadeToBlack', on: false });
await send({ type: 'audio', source: 'program', gainDb: 0 });
const lt = await send({ type: 'lowerThird', visible: true, title: 'x', subtitle: 'y' });
log('lowerThird ack ok=', lt.ok, lt.error);
const outWhileOff = await send({ type: 'output', width: 640, height: 360, videoKbps: 400, audioKbps: 64, fps: 30 });
log('output ack ok=', outWhileOff.ok);

// ---- leave / rejoin while mixing ----
stopCamera('C');
await sleep(3000);
log('after C left: connected=', JSON.stringify(state.cameras.map((c) => [c.name, c.connected])));
await saveProgram('05_after_C_left');
startCamera('C', `ws://127.0.0.1:9000/camera?token=${''}`); // invalid (no token) on purpose
await sleep(500);
startCamera('C', urls.C); // rejoin with the same device identity
await sleep(4000);
log('C rejoined: connected=', state.cameras.find((c) => c.deviceId === ids.C)?.connected, 'kbps', state.cameras.find((c) => c.deviceId === ids.C)?.kbps);
await saveProgram('05b_after_C_rejoined');

// ---- live ----
await send({ type: 'goLive', rtmpUrl });
const outWhileLive = await send({ type: 'output', width: 1280, height: 720 });
log('output change while live rejected:', !outWhileLive.ok);
for (let t = 0; t < liveSeconds; t += 10) {
  await sleep(10000);
  log(`live t+${t + 10}s:`, JSON.stringify(state.live), 'engine', JSON.stringify(state.engine));
  if (t === 20) { await send({ type: 'cut' }); await saveProgram('06_live_cut'); }
}
writeFileSync(`${OUT}state_live.json`, JSON.stringify(state, null, 2));
log('needRtmpUrl count so far', needRtmpUrl);
log('monitor frames by kind [program, preview, camera]:', JSON.stringify(kindCounts));
log('tiers in state:', JSON.stringify(state.cameras.map((c) => [c.name, c.tier])));
console.log('READY_FOR_RELAY_KILL');
// Parent kills the relay now; wait for reconnect handling.
await sleep(Number(process.env.KILL_WAIT_MS ?? 20000));
log('after relay kill: live=', JSON.stringify(state.live), 'needRtmpUrl=', needRtmpUrl);
await saveProgram('07_mixing_after_relay_kill');
await send({ type: 'stopLive' });
await sleep(2000);
log('after stopLive:', JSON.stringify(state.live));
const rev = await send({ type: 'revokeDevice', deviceId: ids.B });
await sleep(1500);
log('revoke B ok=', rev.ok, 'B connected=', state.cameras.find((c) => c.deviceId === ids.B)?.connected ?? 'removed');
for (const c of ['A', 'B']) {
  const tierTally = cams[c].msgs.filter((m) => /tier|tally/.test(m));
  log(`cam${c} tier/tally msgs:`, tierTally.join(' | '));
}
writeFileSync(`${OUT}state_final.json`, JSON.stringify(state, null, 2));
for (const c of Object.values(cams)) { c.ff?.kill(); c.ws.close(); }
admin.close();
setTimeout(() => process.exit(0), 500);
