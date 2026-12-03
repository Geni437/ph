// A presenter going live the way the admin app does (through the API's
// WebSocket ingest) and then stopping: the station must move on within a few
// seconds, not sit in dead air while it waits for a source that has gone.
// Needs a dev stack WITH a publish secret (the API only offers the WebSocket
// ingest then): dev DB, api, media-relay and radio sharing RTMP_PUBLISH_SECRET.
//   API_AUTH_TOKEN=<token> node scripts/live-end-test.mjs
import { spawn } from 'node:child_process';

const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const status = process.env.RADIO_STATUS ?? 'http://127.0.0.1:8003/status';
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const now = async () => (await (await fetch(status)).json());
let failures = 0;
const check = (ok, label) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}`);
  if (!ok) failures++;
};

const target = await (await fetch(`${api}/api/live/publish-url`, {
  method: 'POST',
  headers: { 'content-type': 'application/json', authorization: `Bearer ${process.env.API_AUTH_TOKEN}` },
  body: JSON.stringify({ streamKey: 'radiodesk' }),
})).json();
check(!!target.wsUrl, 'the API offers the WebSocket ingest');
// Node's built-in WebSocket (no dependency).
const ws = await new Promise((resolve, reject) => {
  const s = new WebSocket(target.wsUrl.replace(/^wss:/, 'ws:'));
  s.onopen = () => resolve(s);
  s.onerror = reject;
});
const presenter = spawn(ffmpeg, [
  '-loglevel', 'error', '-re', '-f', 'lavfi', '-i', 'sine=frequency=500:sample_rate=48000,volume=0.1',
  '-c:a', 'aac', '-f', 'flv', 'pipe:1',
], { stdio: ['ignore', 'pipe', 'ignore'] });
presenter.stdout.on('data', (chunk) => ws.readyState === WebSocket.OPEN && ws.send(chunk));
for (let i = 0; i < 20 && (await now()).now?.kind !== 'live'; i++) await sleep(1000);
check((await now()).now?.kind === 'live', 'the presenter is on air');
await sleep(15000);

presenter.kill();
ws.close();
let worst = 0;
const seen = [];
for (let i = 0; i < 25; i++) {
  await sleep(1000);
  const s = await now();
  worst = Math.max(worst, s.lagSeconds);
  seen.push(`${s.now?.kind} ${s.lagSeconds}`);
}
console.log(`     after the stop: ${seen.join(' | ')}`);
check(worst <= 5, `a presenter stopping leaves at most 5 s of dead air: worst lag ${worst.toFixed(2)} s`);
check(worst > 0 && (await now()).lagSeconds < 1, 'and the station is back on time');
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
