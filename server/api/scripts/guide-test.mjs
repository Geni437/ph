// Programme-guide support against a dev stack (dev-db, media-relay, api):
// durations measured for existing files, moving TV and radio entries, resizing
// a live slot, and the live TV still. The caller inserts one ready media item
// titled "Guide clip" (files/guide.mp4) before the API starts, and publishes a
// test picture to rtmp://127.0.0.1:1935/tv/channel.
// Usage: node scripts/guide-test.mjs
import pg from 'pg';

const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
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
  const type = res.headers.get('content-type') ?? '';
  return { status: res.status, type, body: type.includes('json') ? await res.json() : Buffer.from(await res.arrayBuffer()) };
};

let item;
for (let i = 0; i < 20; i++) {
  ({ rows: [item] } = await pool.query(`select id, duration_seconds from media_items where title = 'Guide clip'`));
  if (item?.duration_seconds) break;
  await sleep(500);
}
check(item?.duration_seconds === 30, 'measures the length of files already on the server', `(${item?.duration_seconds}s)`);

const tv = await call('POST', '/api/tv/schedule', { mediaItemId: item.id, dayOfWeek: 2, startTime: '19:00' });
const moved = await call('PATCH', `/api/tv/schedule/${tv.body.id}`, { dayOfWeek: 4, startTime: '20:30' });
check(moved.status === 200 && moved.body.day_of_week === 4 && moved.body.start_time === '20:30:00', 'moves a TV programme to another day and time');
const toDate = await call('PATCH', `/api/tv/schedule/${tv.body.id}`, { airDate: '2026-12-24' });
check(toDate.body.air_date === '2026-12-24' && toDate.body.day_of_week === null, 'turns a weekly programme into a one-off');
const bad = await call('PATCH', `/api/tv/schedule/${tv.body.id}`, { dayOfWeek: 2, airDate: '2026-12-24' });
check(bad.status === 400, 'refuses a day and a date together');

const live = await call('POST', '/api/radio/schedule', { title: 'Evening prayer', isLive: true, durationMinutes: 60, dayOfWeek: 1, startTime: '18:00' });
const resized = await call('PATCH', `/api/radio/schedule/${live.body.id}`, { durationMinutes: 90 });
check(resized.status === 200 && resized.body.duration_minutes === 90, 'lengthens a live slot');
const radioMoved = await call('PATCH', `/api/radio/schedule/${live.body.id}`, { startTime: '18:30' });
check(radioMoved.body.start_time === '18:30:00' && radioMoved.body.duration_minutes === 90, 'moves a radio slot, keeping its length');

let still;
for (let i = 0; i < 10; i++) {
  still = await call('GET', '/api/tv/snapshot.jpg');
  if (still.status === 200) break;
  await sleep(1000);
}
check(still.status === 200 && still.type === 'image/jpeg' && still.body[0] === 0xff && still.body[1] === 0xd8, 'serves a still of the channel', `(${still.body.length} bytes)`);
const t0 = Date.now();
await call('GET', '/api/tv/snapshot.jpg');
check(Date.now() - t0 < 500, 'repeat requests share the cached still');

const thumb = await call('GET', `/api/media/${item.id}/thumbnail.jpg`);
check(thumb.status === 200 && thumb.body[0] === 0xff && thumb.body[1] === 0xd8, 'serves a picture from inside a video file', `(${thumb.body.length} bytes)`);
const t1 = Date.now();
const again = await call('GET', `/api/media/${item.id}/thumbnail.jpg`);
check(again.status === 200 && Date.now() - t1 < 300, 'keeps the picture after the first time');
const long = 'A very long sermon title copied from the video name, '.repeat(6).trim();
const radioLong = await call('POST', '/api/radio/schedule', { title: long, isLive: true, durationMinutes: 30, dayOfWeek: 3, startTime: '07:00' });
check(radioLong.status === 201 && radioLong.body.title === long, 'accepts a long programme title', `(${long.length} characters)`);
const renamed = await call('PATCH', `/api/media/${item.id}`, { title: long });
check(renamed.status === 200, 'accepts a long file title');

await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exit(failures ? 1 : 0);
