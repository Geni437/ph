// The station must never fall behind real time. Runs against a dev stack
// (api/scripts/dev-db.ts, media-relay without RTMP_PUBLISH_SECRET, radio) and
// reads the station's own lag from its status endpoint (sink output vs wall
// clock). Usage: DATABASE_URL=... node scripts/drift-test.mjs
//   1. silence across several block changes stays on time;
//   2. a presenter whose connection delivers only 0.8x real time is kept
//      within a few seconds (gaps instead of an ever-growing delay);
//   3. the station is back on time once they stop.
import { spawn } from 'node:child_process';
import pg from 'pg';

const status = process.env.RADIO_STATUS ?? 'http://127.0.0.1:8003/status';
const rtmp = process.env.RELAY_RTMP ?? 'rtmp://127.0.0.1:1935';
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (ok, label) => {
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}`);
  if (!ok) failures++;
};
const lag = async () => (await (await fetch(status)).json()).lagSeconds;
const kind = async () => (await (await fetch(status)).json()).now?.kind;
/** The largest lag seen over `seconds`, sampled every half second. */
async function worstLag(seconds) {
  let worst = 0;
  for (let i = 0; i < seconds * 2; i++) {
    worst = Math.max(worst, await lag());
    await sleep(500);
  }
  return worst;
}

// Nothing to play: the station airs 30 s silence blocks.
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
await pool.query('delete from radio_schedule');
await pool.query("delete from media_items where content_type = 'radio_track'");
await pool.end();

await sleep(5000);
const silenceWorst = await worstLag(100);
check(silenceWorst < 0.75, `silence over 100 s (3+ block changes) stays on time: worst lag ${silenceWorst.toFixed(2)} s`);

// A presenter on a slow connection: their sound reaches the server at 0.8x.
const presenter = spawn(ffmpeg, [
  '-loglevel', 'error', '-readrate', '0.8', '-f', 'lavfi', '-i', 'sine=frequency=500:sample_rate=48000,volume=0.1',
  '-c:a', 'aac', '-f', 'flv', `${rtmp}/live/radiodesk`,
], { stdio: 'ignore' });
for (let i = 0; i < 20 && (await kind()) !== 'live'; i++) await sleep(1000);
check((await kind()) === 'live', 'the slow presenter is on air');
const liveWorst = await worstLag(60);
check(liveWorst <= 4, `a 0.8x presenter is kept within 4 s of real time: worst lag ${liveWorst.toFixed(2)} s over 60 s`);
presenter.kill();

// When they stop, the station moves on within a few seconds (no long dead air
// while it waits for a source that has gone).
const endWorst = await worstLag(25);
check(endWorst <= 5, `a presenter stopping leaves at most 5 s of dead air: worst lag ${endWorst.toFixed(2)} s`);
for (let i = 0; i < 30 && (await kind()) === 'live'; i++) await sleep(1000);
await sleep(8000);
const afterWorst = await worstLag(40);
check(afterWorst < 0.75, `back on time after the presenter stops: worst lag ${afterWorst.toFixed(2)} s`);

console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exitCode = failures ? 1 : 0;
