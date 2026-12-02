// Cartwall check against a running dev stack: a presenter goes live (a 1 kHz
// tone), a 300 Hz jingle is fired over it, and the station's own output is
// recorded and measured in the 300 Hz band before and during the jingle.
// Usage: node scripts/cart-test.mjs <storageDir>
import { execFileSync, spawn, spawnSync } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import pg from 'pg';

const storage = process.argv[2];
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const relayHttp = process.env.RELAY_HTTP ?? 'http://127.0.0.1:8000';
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
const json = async (method, path, body) => {
  const res = await fetch(`${api}${path}`, {
    method,
    headers: body ? { 'content-type': 'application/json' } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, body: await res.json().catch(() => null) };
};

/** RMS (dB) of [wav] in a narrow band around [hz], between [from] and [to] seconds. */
function bandDb(wav, hz, from, to) {
  return spawnSync(ffmpeg, [
    '-v', 'info', '-ss', String(from), '-to', String(to), '-i', wav,
    '-af', `bandpass=f=${hz}:width_type=h:w=40,astats=metadata=0:reset=0`, '-f', 'null', '-',
  ]).stderr;
}
function rmsOf(stderr) {
  const m = /RMS level dB:\s*(-?[\d.]+|-inf)/.exec(stderr.toString());
  return m ? (m[1] === '-inf' ? -120 : Number(m[1])) : NaN;
}

mkdirSync(join(storage, 'files'), { recursive: true });
execFileSync(ffmpeg, ['-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'sine=frequency=300:duration=6', '-c:a', 'libmp3lame', join(storage, 'files/jingle.mp3')]);
const { rows } = await pool.query(
  `insert into media_items (title, content_type, status, file_path) values ('Station ID', 'jingle', 'ready', 'files/jingle.mp3') returning id`,
);
const jingleId = rows[0].id;

const notLive = await json('POST', '/api/radio/cart', { mediaItemId: jingleId });
check(notLive.status === 409, 'refuses a jingle when nothing is live', `(${notLive.status})`);

const mic = spawn(ffmpeg, ['-loglevel', 'error', '-re', '-f', 'lavfi', '-i', 'sine=frequency=1000', '-c:a', 'aac', '-f', 'flv', 'rtmp://127.0.0.1:1935/live/radio'], { stdio: 'ignore' });
for (let i = 0; i < 30 && (await json('GET', '/api/radio/now')).body.kind !== 'live'; i++) await sleep(1000);
let state = { body: {} };
for (let i = 0; i < 20 && !state.body.live; i++) {
  state = await json('GET', '/api/radio/cart');
  if (!state.body.live) await sleep(1000);
}
check(state.body.live === true, 'the cartwall is ready while live');

// Record the station's own output for 16 s; fire the jingle 6 s in.
const wav = join(storage, 'station.wav');
const rec = spawn(ffmpeg, ['-y', '-loglevel', 'error', '-i', `${relayHttp}/radio/channel.flv`, '-t', '24', '-ac', '1', wav], { stdio: 'ignore' });
await sleep(6000);
const fired = await json('POST', '/api/radio/cart', { mediaItemId: jingleId });
check(fired.status === 200 && fired.body.playing?.title === 'Station ID', 'fires the jingle', JSON.stringify(fired.body));
await new Promise((r) => rec.on('close', r));
mic.kill();

if (process.env.CART_DEBUG) {
  for (let t = 0; t < 16; t++) {
    console.log(`  ${t}s  300Hz ${rmsOf(bandDb(wav, 300, t, t + 1)).toFixed(1)}  1kHz ${rmsOf(bandDb(wav, 1000, t, t + 1)).toFixed(1)}  all ${rmsOf(spawnSync(ffmpeg, ['-v', 'info', '-ss', String(t), '-to', String(t + 1), '-i', wav, '-af', 'astats=metadata=0', '-f', 'null', '-']).stderr).toFixed(1)}`);
  }
}
// Earlier audio already queued for the station plays out first, so the
// presenter and jingle arrive some seconds into the recording: compare the
// quietest and loudest 300 Hz seconds while the presenter is audible.
const seconds = [...Array(24).keys()].map((t) => ({
  jingle: rmsOf(bandDb(wav, 300, t, t + 1)),
  voice: rmsOf(bandDb(wav, 1000, t, t + 1)),
}));
const onAir = seconds.filter((s) => s.voice > -40);
const quiet = Math.min(...onAir.map((s) => s.jingle));
const loud = Math.max(...onAir.map((s) => s.jingle));
check(onAir.length >= 4, 'the presenter is on air', `(${onAir.length} s audible)`);
check(loud - quiet > 15, 'the jingle is heard over the presenter', `(300 Hz band ${quiet.toFixed(1)} dB without, ${loud.toFixed(1)} dB with)`);

await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
