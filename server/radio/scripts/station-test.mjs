// End-to-end check of the radio station against a running dev stack
// (api/scripts/dev-db.ts, media-relay, api, radio; see server/README.md
// "Radio"). Adds two test tracks, then checks: rotation on air -> a presenter's
// microphone takes over -> back to rotation -> "Same as the Studio" carries
// the Studio -> a scheduled recording airs. Prints what /api/radio/now says
// at each step. Usage: node scripts/station-test.mjs <storageDir>
import { spawn, execFileSync } from 'node:child_process';
import { mkdirSync } from 'node:fs';
import { join } from 'node:path';
import pg from 'pg';

const storage = process.argv[2];
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const relayHls = process.env.RELAY_HTTP ?? 'http://127.0.0.1:8000';
const rtmp = process.env.RELAY_RTMP ?? 'rtmp://127.0.0.1:1935';
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;

const now = async () => (await fetch(`${api}/api/radio/now`)).json();
async function expectKind(kind, label, timeoutMs = 20000) {
  const until = Date.now() + timeoutMs;
  let last;
  while (Date.now() < until) {
    last = await now();
    if (last.kind === kind) {
      console.log(`ok   ${label}: ${last.kind} "${last.title}"`);
      return;
    }
    await sleep(1000);
  }
  failures++;
  console.log(`FAIL ${label}: expected ${kind}, got ${JSON.stringify(last)}`);
}

mkdirSync(join(storage, 'radio-test'), { recursive: true });
for (const [name, freq] of [['track-a', 440], ['track-b', 660]]) {
  execFileSync(ffmpeg, ['-y', '-loglevel', 'error', '-f', 'lavfi', '-i', `sine=frequency=${freq}:duration=40`, '-c:a', 'libmp3lame', join(storage, 'radio-test', `${name}.mp3`)]);
}
await pool.query(`delete from radio_schedule`);
await pool.query(`delete from media_items where content_type = 'radio_track'`);
await pool.query(
  `insert into media_items (title, content_type, status, file_path) values
   ('Worship A', 'radio_track', 'ready', 'radio-test/track-a.mp3'),
   ('Worship B', 'radio_track', 'ready', 'radio-test/track-b.mp3')`,
);

await expectKind('rotation', 'rotation on air');
// The first 4 s segment has to exist before the playlist does.
let listenable = false;
for (let i = 0; i < 20 && !listenable; i++) {
  const playlist = await fetch(`${relayHls}/hls/radio/channel/index.m3u8`);
  listenable = playlist.ok && (await playlist.text()).includes('#EXTINF');
  if (!listenable) await sleep(1000);
}
if (listenable) console.log('ok   members can listen: HLS playlist is live');
else { failures++; console.log('FAIL HLS playlist never appeared'); }

const publish = (path, extra = []) => spawn(ffmpeg, [
  '-loglevel', 'error', '-re', '-f', 'lavfi', '-i', 'sine=frequency=880',
  ...extra, '-c:a', 'aac', '-f', 'flv', `${rtmp}${path}`,
], { stdio: 'ignore' });

const mic = publish('/live/radio');
await expectKind('live', 'presenter microphone takes over');
mic.kill();
await expectKind('rotation', 'back to rotation when the presenter stops', 30000);

await fetch(`${api}/api/radio/settings`, {
  method: 'PUT',
  headers: { 'content-type': 'application/json', ...(process.env.API_AUTH_TOKEN ? { authorization: `Bearer ${process.env.API_AUTH_TOKEN}` } : {}) },
  body: JSON.stringify({ followStudio: true }),
});
const studio = spawn(ffmpeg, [
  '-loglevel', 'error', '-re', '-f', 'lavfi', '-i', 'testsrc=size=320x180:rate=30', '-f', 'lavfi', '-i', 'sine=frequency=330',
  '-c:v', 'libx264', '-preset', 'ultrafast', '-g', '60', '-c:a', 'aac', '-f', 'flv', `${rtmp}/live/main`,
], { stdio: 'ignore' });
await expectKind('studio', 'Same as the Studio carries the service');
studio.kill();
await fetch(`${api}/api/radio/settings`, { method: 'PUT', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ followStudio: false }) });
await expectKind('rotation', 'back to rotation after the service', 30000);

// A one-off recording that started 5 s ago: the station cuts over to it.
const { rows } = await pool.query(`select id from media_items where title = 'Worship B'`);
const created = await fetch(`${api}/api/radio/schedule`, {
  method: 'POST',
  headers: { 'content-type': 'application/json' },
  body: JSON.stringify({
    title: 'Morning Devotion',
    mediaItemId: rows[0].id,
    airDate: new Date().toISOString().slice(0, 10),
    startTime: new Date(Date.now() + 15000).toISOString().slice(11, 19),
  }),
});
console.log(created.ok ? 'ok   schedule entry created' : `FAIL schedule entry: ${created.status} ${await created.text()}`);
await expectKind('scheduled', 'scheduled recording airs at its time', 60000);
const schedule = await (await fetch(`${api}/api/radio/schedule`)).json();
console.log(`     schedule lists ${schedule.length} entry: ${schedule[0]?.title} (${schedule[0]?.media_title})`);

await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
