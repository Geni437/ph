// TV sections and uploads into a section, against a dev stack (dev-db + this
// API, no API_AUTH_TOKEN; the TV service NOT running, so the plan proxy's
// "not running" answer is checked).
// Usage: DATABASE_URL=... node scripts/sections-test.mjs
import pg from 'pg';

const api = process.env.API_URL ?? 'http://127.0.0.1:3000';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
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
  return { status: res.status, body: text ? JSON.parse(text) : null };
};

await pool.query(`delete from media_items where content_type = 'tv_filler'`);
await pool.query(`delete from tv_sections where name not in ('Sermons', 'Testimonies', 'Worship', 'Teachings', 'Announcements')`);

const list = await call('GET', '/api/tv/sections');
check(
  list.status === 200 && JSON.stringify(list.body.map((s) => s.name)) === JSON.stringify(['Sermons', 'Testimonies', 'Worship', 'Teachings', 'Announcements']),
  'lists the five sections in order',
);
check(list.body[0].item_count === 0, 'with how many videos each holds');
const [sermons, testimonies] = list.body;

const made = await call('POST', '/api/tv/sections', { name: '  Youth  ' });
check(made.status === 201 && made.body.name === 'Youth' && made.body.sort_order === 6, 'adds a section at the end');
check((await call('POST', '/api/tv/sections', { name: '   ' })).status === 400, 'refuses a blank name');
const renamed = await call('PATCH', `/api/tv/sections/${made.body.id}`, { name: 'Youth night' });
check(renamed.status === 200 && renamed.body.name === 'Youth night', 'renames a section');
const ids = list.body.map((s) => s.id);
await call('PUT', '/api/tv/sections/order', { ids: [made.body.id, ...ids] });
check((await call('GET', '/api/tv/sections')).body[0].name === 'Youth night', 'reorders sections');
await call('PUT', '/api/tv/sections/order', { ids: [...ids, made.body.id] });

const one = await call('POST', '/api/media', { title: 'Sermon one', sectionId: sermons.id });
check(one.status === 201 && one.body.content_type === 'tv_filler' && one.body.section_id === sermons.id, 'an upload into a section is a playlist video there');
const two = await call('POST', '/api/media', { title: 'Sermon two', sectionId: sermons.id });
check(two.body.sort_order === one.body.sort_order + 1, 'the next upload follows the last one', `(${one.body.sort_order} → ${two.body.sort_order})`);
check((await call('POST', '/api/media', { title: 'x', sectionId: '00000000-0000-0000-0000-000000000000' })).status === 400, 'refuses an unknown section');

const t = await call('POST', '/api/media', { title: 'Testimony', sectionId: testimonies.id });
const moved = await call('PATCH', `/api/media/${one.body.id}`, { sectionId: testimonies.id });
check(moved.status === 200 && moved.body.section_id === testimonies.id && moved.body.sort_order > t.body.sort_order, 'moving a video puts it last in its new section');
const fixed = await call('PATCH', `/api/media/${two.body.id}`, { tvFixed: true });
check(fixed.status === 200 && fixed.body.tv_fixed === true && fixed.body.section_id === sermons.id, 'a video can be set to a fixed time and keeps its section');
const loop = await call('PATCH', `/api/media/${two.body.id}`, { tvFixed: false });
check(loop.body.tv_fixed === false, 'and put back in the loop');
check((await call('PATCH', `/api/media/${two.body.id}`, { tvFixed: 'yes' })).status === 400, 'refuses a tvFixed that is not true or false');
const tvVideo = await call('POST', '/api/media', { title: 'Old programme', contentType: 'other' });
const sorted = await call('PATCH', `/api/media/${tvVideo.body.id}`, { sectionId: sermons.id });
check(sorted.body.section_id === sermons.id, 'an unsorted TV video can be moved into a section');
const renamedTv = await call('PATCH', `/api/media/${tvVideo.body.id}`, { title: 'Old programme 2' });
check(renamedTv.body.section_id === sermons.id, 'renaming a TV video keeps its section');
const out = await call('PATCH', `/api/media/${two.body.id}`, { contentType: 'radio_track' });
check(out.body.section_id === null, 'a video that stops being TV leaves its section');

const busy = await call('DELETE', `/api/tv/sections/${testimonies.id}`);
check(busy.status === 409 && busy.body.error === 'Move or delete the videos in this section first', 'refuses to delete a section with videos');
check((await call('DELETE', `/api/tv/sections/${made.body.id}`)).status === 204, 'deletes an empty section');

const plan = await call('GET', '/api/tv/plan?day=2026-12-15');
check(plan.status === 503 && plan.body.error === "The TV channel isn't running", 'says so when the TV channel is down');

await pool.query(`delete from media_items where title in ('Sermon one', 'Sermon two', 'Testimony', 'Old programme 2')`);
await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exitCode = failures ? 1 : 0;
