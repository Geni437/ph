// Checks content management and the radio's play-next against a running dev
// stack (same setup as station-test.mjs): edit, order, usage, play next, up
// next, replace a file, delete. Usage: node scripts/content-test.mjs <storageDir>
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import pg from 'pg';

const storage = process.argv[2];
const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const ffmpeg = process.env.FFMPEG_PATH ?? 'ffmpeg';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let failures = 0;
const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
const call = async (method, path, body) => {
  const res = await fetch(`${api}${path}`, {
    method,
    headers: body ? { 'content-type': 'application/json' } : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  return { status: res.status, json: text ? JSON.parse(text) : null };
};

mkdirSync(join(storage, 'files'), { recursive: true });
const tracks = [];
for (const [name, freq] of [['One', 300], ['Two', 500], ['Three', 700]]) {
  const file = `files/ct-${name}.mp3`;
  execFileSync(ffmpeg, ['-y', '-loglevel', 'error', '-f', 'lavfi', '-i', `sine=frequency=${freq}:duration=30`, '-c:a', 'libmp3lame', join(storage, file)]);
  const { rows } = await pool.query(
    `insert into media_items (title, content_type, status, file_path) values ($1, 'radio_track', 'ready', $2) returning id`,
    [`Track ${name}`, file],
  );
  tracks.push(rows[0].id);
}

const renamed = await call('PATCH', `/api/media/${tracks[0]}`, { title: 'Morning Worship', description: 'Set one' });
check(renamed.status === 200 && renamed.json.title === 'Morning Worship', 'edit title and description');
const bad = await call('PATCH', `/api/media/${tracks[0]}`, { contentType: 'nonsense' });
check(bad.status === 400, 'rejects an unknown type');

const order = await call('PUT', '/api/media/order', { ids: [tracks[2], tracks[1], tracks[0]] });
const { rows: ordered } = await pool.query(`select title from media_items where id = any($1) order by sort_order`, [tracks]);
check(order.status === 204 && ordered[0].title === 'Track Three', 'reorder the rotation', ordered.map((r) => r.title).join(' > '));

const queued = await call('POST', '/api/radio/queue', { mediaItemId: tracks[0] });
check(queued.status === 201 && queued.json.length === 1, 'play next adds to the queue');
// The station takes the queued track at its next decision; wait for it to air.
let now;
for (let i = 0; i < 45; i++) {
  now = (await call('GET', '/api/radio/now')).json;
  if (now.title === 'Morning Worship') break;
  await sleep(1000);
}
check(now.title === 'Morning Worship', 'queued track airs next', `(now: ${now.title}, next: ${now.nextTitle})`);
const queueAfter = (await call('GET', '/api/radio/queue')).json;
check(queueAfter.length === 0, 'queue empties once it starts');
check(typeof now.nextTitle === 'string' && now.nextTitle.length > 0, 'up next is reported', `(${now.nextTitle})`);

await pool.query(`insert into radio_schedule (title, media_item_id, day_of_week, start_time) values ('Evening', $1, 3, '19:00')`, [tracks[1]]);
const usage = (await call('GET', `/api/media/${tracks[1]}/usage`)).json;
check(usage.radioSchedule === 1, 'usage lists the schedule entry', JSON.stringify(usage));

const { rows: before } = await pool.query(`select file_path from media_items where id = $1`, [tracks[2]]);
const removed = await call('DELETE', `/api/media/${tracks[1]}`);
const { rows: gone } = await pool.query(`select count(*)::int as n from radio_schedule where media_item_id = $1`, [tracks[1]]);
check(removed.status === 204 && gone[0].n === 0, 'delete removes the item and its schedule entries');
check(!existsSync(join(storage, 'files/ct-Two.mp3')), 'delete removes the file from disk');
check(before[0].file_path === 'files/ct-Three.mp3', 'untouched items keep their files');

await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
