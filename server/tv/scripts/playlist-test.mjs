// The playlist plan against a dev database (server/api: npm run dev-db) and
// this service's dist/ build, started by the caller with TV_TIMEZONE set:
//   DATABASE_URL=... MEDIA_STORAGE_DIR=. TV_TIMEZONE=Africa/Johannesburg node dist/index.js
// Usage: DATABASE_URL=... node scripts/playlist-test.mjs
import { readFileSync } from 'node:fs';
import pg from 'pg';

const tv = process.env.TV_STATUS_URL ?? 'http://127.0.0.1:8004';
const pool = new pg.Pool({ connectionString: process.env.DATABASE_URL });
let failures = 0;
const check = (ok, label, detail = '') => {
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${label}${detail ? ` ${detail}` : ''}`);
};
/** The compact plan ({ items, blocks: [index, startMs, endMs] }) as plain blocks. */
const expand = (p) =>
  p.blocks.map(([i, s, e]) => ({ ...p.items[i], startsAt: new Date(s).toISOString(), endsAt: new Date(e).toISOString() }));
const today = new Intl.DateTimeFormat('en-CA', { timeZone: 'Africa/Johannesburg' }).format(new Date());

await pool.query(`delete from media_items where content_type in ('tv_filler', 'other')`);
await pool.query(readFileSync(new URL('../../db/init/009_tv_fixed.sql', import.meta.url), 'utf8'));
// Filler from before sections, then the migration again: it must be safe to re-run.
await pool.query(`insert into media_items (title, content_type, status) values ('Old filler', 'tv_filler', 'ready')`);
await pool.query(readFileSync(new URL('../../db/init/008_tv_sections.sql', import.meta.url), 'utf8'));
const { rows: sections } = await pool.query(`select id, name from tv_sections order by sort_order`);
check(
  JSON.stringify(sections.map((s) => s.name)) === JSON.stringify(['Sermons', 'Testimonies', 'Worship', 'Teachings', 'Announcements']),
  'seeds the five sections in order',
);
const { rows: [old] } = await pool.query(`select s.name from media_items m join tv_sections s on s.id = m.section_id where m.title = 'Old filler'`);
check(old?.name === 'Announcements', 'existing filler lands in Announcements');

const add = async (title, section, seconds, order) => {
  const { rows: [r] } = await pool.query(
    `insert into media_items (title, content_type, status, file_path, duration_seconds, section_id, sort_order)
     values ($1, 'tv_filler', 'ready', 'none.mp4', $2, $3, $4) returning id`,
    [title, seconds, section, order],
  );
  return r.id;
};
await pool.query(`delete from media_items where title = 'Old filler'`);
await add('Testimony one', sections[1].id, 45, 1);
await add('Sermon one', sections[0].id, 30, 1);
await add('Sermon two', sections[0].id, 30, 2);

const res = await fetch(`${tv}/plan?day=${today}`);
const raw = res.status === 200 ? await res.json() : { items: [], blocks: [] };
check(Array.isArray(raw.items) && Array.isArray(raw.blocks), 'sends each video once, then compact blocks');
const plan = expand(raw);
check(res.status === 200 && plan.length > 1000, 'plans the whole day', `(${plan.length} blocks)`);
check(
  JSON.stringify(plan.slice(0, 6).map((b) => b.title)) ===
    JSON.stringify(rotate(plan)),
  'plays sections in order, then each section in its own order',
);
let contiguous = true;
for (let i = 1; i < plan.length; i++) if (plan[i].startsAt !== plan[i - 1].endsAt) contiguous = false;
check(contiguous, 'with nothing scheduled, the day is filled end to end');
check(plan[0].sectionName === 'Sermons' || plan[0].sectionName === 'Testimonies', 'blocks carry their section');
check((await fetch(`${tv}/plan?day=nonsense`)).status === 400, 'refuses a bad day');

// A clock-time programme at 12:00 (10 minutes) takes its time back from the playlist.
const { rows: [prog] } = await pool.query(
  `insert into media_items (title, content_type, status, file_path, duration_seconds) values ('Noon service', 'other', 'ready', 'x.mp4', 600) returning id`,
);
await pool.query(`insert into tv_schedule (media_item_id, air_date, start_time) values ($1, $2, '12:00')`, [prog.id, today]);
const noon = Date.parse(`${today}T12:00:00+02:00`);
const withSlot = expand(await (await fetch(`${tv}/plan?day=${today}`)).json());
check(
  !withSlot.some((b) => Date.parse(b.startsAt) < noon + 600_000 && Date.parse(b.endsAt) > noon),
  'nothing from the playlist overlaps a scheduled programme',
);
check(withSlot.some((b) => Date.parse(b.startsAt) === noon + 600_000), 'the playlist resumes the moment it ends');
check(withSlot.some((b) => Date.parse(b.endsAt) === noon), 'the item before it is cut at its start');
await pool.query(`delete from media_items where id = $1`, [prog.id]);

// Every TV video is in the loop: an unsorted one plays after the sections; a fixed one doesn't.
const { rows: [unsorted] } = await pool.query(
  `insert into media_items (title, content_type, status, file_path, duration_seconds) values ('Unsorted programme', 'other', 'ready', 'u.mp4', 20) returning id`,
);
const { rows: [pinned] } = await pool.query(
  `insert into media_items (title, content_type, status, file_path, duration_seconds, tv_fixed) values ('Fixed programme', 'other', 'ready', 'f.mp4', 20, true) returning id`,
);
const looped = expand(await (await fetch(`${tv}/plan?day=${today}`)).json());
const firstUnsorted = looped.findIndex((b) => b.title === 'Unsorted programme');
check(firstUnsorted >= 0, 'a TV video not in any section still plays in the loop');
check(firstUnsorted < 0 || looped[firstUnsorted - 1]?.title === 'Testimony one' || firstUnsorted === 0, 'after the last section', `(${looped[firstUnsorted - 1]?.title})`);
check(!looped.some((b) => b.title === 'Fixed programme'), 'a fixed-time video stays out of the loop');
await pool.query(`delete from media_items where id = any($1)`, [[unsorted.id, pinned.id]]);

await pool.query(`delete from media_items where content_type = 'tv_filler'`);
check((await (await fetch(`${tv}/plan?day=${today}`)).json()).blocks.length === 0, 'an empty playlist plans nothing');

/** The order must be the fixed cycle Sermon one → Sermon two → Testimony one, from wherever the day starts. */
function rotate(p) {
  const cycle = ['Sermon one', 'Sermon two', 'Testimony one'];
  const at = cycle.indexOf(p[0]?.title);
  return Array.from({ length: 6 }, (_, i) => cycle[(at + i) % 3]);
}

await pool.end();
console.log(failures ? `${failures} check(s) failed` : 'all checks passed');
process.exitCode = failures ? 1 : 0;
