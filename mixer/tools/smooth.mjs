// Smoothness probe: acts as the admin app, puts the first connected camera on
// program, asks for monitor frames at <fps>, and prints once a second what the
// engine's stats say (frames per stage, repeats/skips in the mix, output
// cadence) next to how many monitor JPEGs actually arrived here and their
// largest gap. Start the engine with MIXER_STATS=1 to also get its own log.
// Usage: node smooth.mjs <key> [seconds=60] [monitorFps=30] [rtmpUrl]
// (PREVIEW=1 puts the camera on Preview instead of Program.)
import WebSocket from 'ws';

const [key, secondsArg, fpsArg, rtmpUrl] = process.argv.slice(2);
const seconds = Number(secondsArg ?? 60);
const fps = Number(fpsArg ?? 30);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const admin = new WebSocket(`ws://127.0.0.1:${process.env.CONTROL_PORT ?? 9001}/control?key=${key}`);
admin.binaryType = 'nodebuffer';
let state;
const frames = [[], [], []];
admin.on('message', (d, bin) => {
  if (bin) {
    frames[d[0]]?.push(performance.now());
    return;
  }
  const m = JSON.parse(d.toString());
  if (m.type === 'state') state = m;
  else if (m.type === 'ack' && !m.ok) console.log('ACK FAIL', m.error);
});
await new Promise((r, j) => { admin.on('open', r); admin.on('error', j); });
const send = (cmd) => admin.send(JSON.stringify({ ...cmd, id: String(Math.random()) }));
send({ type: 'previewFrames', fps });

const t0 = Date.now();
let cam;
while (!(cam = state?.cameras.find((c) => c.connected)) && Date.now() - t0 < 60_000) await sleep(250);
if (!cam) { console.log('no camera connected'); process.exit(1); }
console.log('camera', cam.deviceId, cam.name);
if (process.env.PREVIEW) {
  send({ type: 'setPreview', cameraId: cam.deviceId });
} else if (state.program !== cam.deviceId) {
  send({ type: 'setPreview', cameraId: cam.deviceId });
  await sleep(300);
  send({ type: 'cut' });
}
if (rtmpUrl) send({ type: 'goLive', rtmpUrl });

const summary = (ts) => {
  const gaps = ts.slice(1).map((t, i) => t - ts[i]);
  return { n: ts.length, maxGapMs: gaps.length ? Math.round(Math.max(...gaps)) : null };
};
const totals = { samples: 0, repeat: 0, fresh: 0, skipped: 0, mixFrames: 0, mon: [0, 0, 0], monGaps: [] };
const end = Date.now() + seconds * 1000;
await sleep(3000);
frames.forEach((f) => f.splice(0));
while (Date.now() < end) {
  await sleep(1000);
  const c = state.cameras.find((x) => x.deviceId === cam.deviceId);
  const mon = frames.map((f) => summary(f.splice(0)));
  const s = c?.stats ?? {};
  const mix = state.engine?.stats ?? {};
  totals.repeat += s.shownRepeat ?? 0;
  totals.fresh += s.shownNew ?? 0;
  totals.skipped += s.shownSkipped ?? 0;
  totals.samples++;
  totals.mixFrames += mix.fps ?? 0;
  mon.forEach((m, i) => { totals.mon[i] += m.n; });
  totals.monGaps.push(mon[0].maxGapMs ?? 0);
  console.log(JSON.stringify({ tier: c?.tier, cam: s, mix, monitors: { program: mon[0], preview: mon[1], tiles: mon[2] }, live: state.live?.state }));
}
console.log('TOTAL', JSON.stringify({
  seconds,
  programShownNew: totals.fresh,
  programShownRepeat: totals.repeat,
  programShownSkipped: totals.skipped,
  repeatPct: +(100 * totals.repeat / Math.max(1, totals.fresh + totals.repeat)).toFixed(1),
  mixFps: +(totals.mixFrames / totals.samples).toFixed(1),
  monitorFps: totals.mon.map((n) => +(n / totals.samples).toFixed(1)),
  programMonitorWorstGapMs: Math.max(...totals.monGaps),
}));
if (rtmpUrl) { send({ type: 'stopLive' }); await sleep(2500); }
process.exit(0);
